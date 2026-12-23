import asyncio
import json
import os
import random
import secrets
import string
from dataclasses import dataclass, field
from typing import Dict, Optional, Set

from websockets.asyncio.server import serve
from websockets.exceptions import ConnectionClosed


SUITS = ("bastos", "copes", "espases", "oros")
MAX_PLAYERS = 4


def clean_name(value, fallback):
    name = str(value or "").strip()
    name = "".join(ch for ch in name if ch.isprintable())[:24]
    return name or fallback


def clean_code(value):
    return str(value or "").strip().upper()[:6]


@dataclass
class Player:
    websocket: object
    name: str
    seat: int
    ready: bool = False
    connected: bool = True


@dataclass
class Room:
    code: str
    players: Dict[int, Player] = field(default_factory=dict)
    host_seat: int = 0
    phase: str = "lobby"
    piles: list = field(default_factory=list)
    active: list = field(default_factory=list)
    center: list = field(default_factory=list)
    active_index: int = 0
    in_penalty: bool = False
    penalty_owner: int = -1
    penalty_remaining: int = 0
    tapet: bool = False
    winner: Optional[int] = None
    round_owner: Optional[int] = None
    round_collected: int = 0
    round_kind: str = ""
    round_message: str = ""


rooms: Dict[str, Room] = {}
client_rooms: Dict[object, str] = {}


def generate_code():
    alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    while True:
        code = "".join(secrets.choice(alphabet) for _ in range(6))
        if code not in rooms:
            return code


def next_seat(room):
    used = set(room.players)
    for seat in range(MAX_PLAYERS):
        if seat not in used:
            return seat
    return None


def next_active(room, seat):
    for offset in range(1, len(room.players) + 1):
        candidate = (seat + offset) % len(room.players)
        if room.active[candidate]:
            return candidate
    return seat


def special(rank):
    return rank == 1 or rank >= 10


def penalty_count(rank):
    return {10: 1, 11: 2, 12: 3, 1: 4}.get(rank, 0)


def remove_empty(room):
    for seat in range(len(room.players)):
        if room.active[seat] and not room.piles[seat]:
            room.active[seat] = False
    active_count = sum(room.active)
    if active_count == 1:
        room.winner = room.active.index(True)
        room.phase = "victory"
        return True
    if not room.active[room.active_index]:
        room.active_index = next_active(room, room.active_index)
    return False


def update_tapet(room):
    room.tapet = (
        len(room.center) >= 2
        and room.center[-1]["rank"] == room.center[-2]["rank"]
    )


def start_game(room):
    deck = [{"suit": suit, "rank": rank} for suit in SUITS for rank in range(1, 13)]
    random.shuffle(deck)
    count = len(room.players)
    room.piles = [[] for _ in range(count)]
    room.active = [True for _ in range(count)]
    for index, card in enumerate(deck):
        room.piles[index % count].append(card)
    room.center = []
    room.active_index = 0
    room.in_penalty = False
    room.penalty_owner = -1
    room.penalty_remaining = 0
    room.tapet = False
    room.winner = None
    room.round_owner = None
    room.round_collected = 0
    room.round_kind = ""
    room.round_message = ""
    room.phase = "play"


def snapshot(room, recipient_seat):
    players = []
    for seat in sorted(room.players):
        player = room.players[seat]
        players.append({
            "seat": seat,
            "name": player.name,
            "ready": player.ready,
            "connected": player.connected,
            "count": len(room.piles[seat]) if room.phase != "lobby" else 0,
            "active": room.active[seat] if room.phase != "lobby" else True,
        })

    center_card = room.center[-1] if room.center else None
    own_card = None
    if room.phase != "lobby" and recipient_seat in room.players:
        pile = room.piles[recipient_seat]
        if pile:
            own_card = pile[-1]

    return {
        "type": "snapshot",
        "code": room.code,
        "phase": room.phase,
        "host_seat": room.host_seat,
        "seat": recipient_seat,
        "players": players,
        "active_index": room.active_index,
        "in_penalty": room.in_penalty,
        "penalty_owner": room.penalty_owner,
        "penalty_remaining": room.penalty_remaining,
        "tapet": room.tapet,
        "center_card": center_card,
        "own_card": own_card,
        "winner": room.winner,
        "round_owner": room.round_owner,
        "round_collected": room.round_collected,
        "round_kind": room.round_kind,
        "round_message": room.round_message,
    }


async def send(room, websocket=None, recipient_seat=None):
    for seat, player in list(room.players.items()):
        if websocket is not None and player.websocket is not websocket:
            continue
        if not player.connected:
            continue
        try:
            await player.websocket.send(json.dumps(snapshot(room, seat)))
        except ConnectionClosed:
            player.connected = False


async def broadcast(room):
    await send(room)


async def send_error(websocket, message):
    await websocket.send(json.dumps({"type": "error", "message": message}))


def player_from_ws(room, websocket):
    for seat, player in room.players.items():
        if player.websocket is websocket:
            return seat
    return None


def play_card(room):
    seat = room.active_index
    if not room.piles[seat]:
        room.active[seat] = False
        if remove_empty(room):
            room.phase = "victory"
            return
        room.active_index = next_active(room, seat)
        return

    card = room.piles[seat].pop()
    room.center.append(card)
    update_tapet(room)

    rank = card["rank"]
    if room.in_penalty:
        if special(rank):
            room.in_penalty = True
            room.penalty_owner = seat
            room.penalty_remaining = penalty_count(rank)
            room.active_index = next_active(room, seat)
            return
        room.penalty_remaining -= 1
        if room.penalty_remaining <= 0:
            resolve_penalty(room, room.penalty_owner)
            return
        room.active_index = next_active(room, seat)
        return

    if special(rank):
        room.in_penalty = True
        room.penalty_owner = seat
        room.penalty_remaining = penalty_count(rank)
        room.active_index = next_active(room, seat)
        return

    room.active_index = next_active(room, seat)


def resolve_tap(room, seat):
    if not room.tapet:
        punish_false_tap(room, seat)
        return

    collected = list(room.center)
    room.piles[seat] = collected + room.piles[seat]
    room.center = []
    room.tapet = False
    room.in_penalty = False
    room.penalty_owner = -1
    room.penalty_remaining = 0
    room.active_index = seat
    room.round_owner = seat
    room.round_collected = len(collected)
    room.round_kind = "valid"
    room.round_message = "Tapet! El jugador %d s'emporta %d cartes." % (
        seat + 1,
        len(collected),
    )
    room.phase = "round_result"
    if remove_empty(room):
        room.phase = "victory"


def punish_false_tap(room, seat):
    distributed = 0
    for other in range(len(room.players)):
        if other == seat or not room.active[other]:
            continue
        if not room.piles[seat]:
            break
        room.piles[other].append(room.piles[seat].pop())
        distributed += 1

    room.round_owner = seat
    room.round_collected = distributed
    room.round_kind = "false"
    room.round_message = (
        "Tapet fals del jugador %d: ha repartit una carta a cada adversari."
        % (seat + 1)
    )
    room.phase = "round_result"
    if remove_empty(room):
        room.phase = "victory"


def resolve_penalty(room, owner):
    collected = list(room.center)
    room.piles[owner] = collected + room.piles[owner]
    room.center = []
    room.tapet = False
    room.in_penalty = False
    room.penalty_owner = -1
    room.penalty_remaining = 0
    room.active_index = owner
    room.round_owner = owner
    room.round_collected = len(collected)
    room.round_kind = "penalty"
    room.round_message = "El jugador %d guanya la ronda i s'emporta %d cartes." % (
        owner + 1,
        len(collected),
    )
    room.phase = "round_result"
    if remove_empty(room):
        room.phase = "victory"


async def handle_message(websocket, message):
    try:
        data = json.loads(message)
    except json.JSONDecodeError:
        await send_error(websocket, "Missatge no vàlid.")
        return

    action = data.get("action")

    if action == "create":
        code = generate_code()
        player = Player(websocket, clean_name(data.get("name"), "Jugador 1"), 0)
        room = Room(code=code, players={0: player}, host_seat=0)
        rooms[code] = room
        client_rooms[websocket] = code
        await broadcast(room)
        return

    code = client_rooms.get(websocket)
    room = rooms.get(code)

    if action == "join":
        requested_code = clean_code(data.get("code"))
        room = rooms.get(requested_code)
        if not room:
            await send_error(websocket, "No existeix cap sala amb aquest codi.")
            return
        if room.phase != "lobby":
            await send_error(websocket, "La partida ja ha començat.")
            return
        seat = next_seat(room)
        if seat is None:
            await send_error(websocket, "La sala està plena.")
            return
        player = Player(
            websocket,
            clean_name(data.get("name"), "Jugador %d" % (seat + 1)),
            seat,
        )
        room.players[seat] = player
        client_rooms[websocket] = requested_code
        await broadcast(room)
        return

    if not room:
        await send_error(websocket, "No estàs dins d'una sala.")
        return

    seat = player_from_ws(room, websocket)
    if seat is None:
        await send_error(websocket, "No ets membre d'aquesta sala.")
        return

    if action == "ready":
        room.players[seat].ready = not room.players[seat].ready
        await broadcast(room)
    elif action == "start":
        if seat != room.host_seat:
            await send_error(websocket, "Només l'amfitrió pot començar.")
        elif len(room.players) < 2:
            await send_error(websocket, "Calen com a mínim dos jugadors.")
        else:
            start_game(room)
            await broadcast(room)
    elif action == "play":
        if room.phase != "play" or room.active_index != seat:
            await send_error(websocket, "Encara no és el teu torn.")
            return
        play_card(room)
        await broadcast(room)
    elif action == "tap":
        if room.phase != "play":
            await send_error(websocket, "Ara no pots picar.")
            return
        resolve_tap(room, seat)
        await broadcast(room)
    elif action == "next":
        if room.phase != "round_result":
            await send_error(websocket, "No hi ha cap ronda per avançar.")
            return
        result_owner = room.round_owner
        round_kind = room.round_kind
        room.phase = "play"
        if round_kind != "false":
            room.center = []
        room.tapet = False
        room.in_penalty = False
        room.penalty_owner = -1
        room.penalty_remaining = 0
        room.round_owner = None
        room.round_collected = 0
        room.round_kind = ""
        room.round_message = ""
        room.active_index = result_owner if result_owner is not None else room.active_index
        await broadcast(room)
    elif action == "leave":
        await leave_room(websocket)


async def leave_room(websocket):
    code = client_rooms.pop(websocket, None)
    room = rooms.get(code)
    if not room:
        return
    seat = player_from_ws(room, websocket)
    if seat is None:
        return

    del room.players[seat]
    if not room.players:
        rooms.pop(code, None)
        return

    if room.host_seat == seat:
        room.host_seat = min(room.players)

    remapped = {}
    for new_seat, old_seat in enumerate(sorted(room.players)):
        player = room.players[old_seat]
        player.seat = new_seat
        remapped[new_seat] = player
    room.players = remapped
    if room.host_seat not in room.players:
        room.host_seat = min(room.players)

    room.phase = "lobby"
    room.piles = []
    room.active = []
    room.center = []
    room.active_index = 0
    room.in_penalty = False
    room.penalty_owner = -1
    room.penalty_remaining = 0
    room.tapet = False
    room.winner = None
    await broadcast(room)


async def websocket_handler(websocket):
    try:
        async for message in websocket:
            await handle_message(websocket, message)
    except ConnectionClosed:
        pass
    finally:
        await leave_room(websocket)


async def main():
    port = int(os.getenv("PORT", "8080"))
    host = os.getenv("HOST", "0.0.0.0")
    async with serve(websocket_handler, host, port, ping_interval=20, ping_timeout=20):
        print("Tapet multiplayer server listening on %s:%d" % (host, port))
        await asyncio.Future()


if __name__ == "__main__":
    asyncio.run(main())
