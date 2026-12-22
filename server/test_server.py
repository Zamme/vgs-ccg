import unittest

from server import (
    Room,
    next_active,
    penalty_count,
    play_card,
    punish_false_tap,
    resolve_tap,
    start_game,
)


class FakePlayer:
    def __init__(self, seat, name):
        self.websocket = object()
        self.name = name
        self.seat = seat
        self.ready = False
        self.connected = True


class MultiplayerServerTests(unittest.TestCase):
    def make_room(self, count=2):
        room = Room(code="TEST12")
        room.players = {seat: FakePlayer(seat, "Jugador %d" % (seat + 1)) for seat in range(count)}
        start_game(room)
        return room

    def test_deck_is_split_between_players(self):
        room = self.make_room()
        self.assertEqual(sum(len(pile) for pile in room.piles), 48)
        self.assertEqual(len(room.piles[0]), 24)
        self.assertEqual(len(room.piles[1]), 24)

    def test_next_active_skips_eliminated_players(self):
        room = self.make_room(3)
        room.active = [True, False, True]
        self.assertEqual(next_active(room, 0), 2)

    def test_special_card_starts_penalty(self):
        room = self.make_room()
        room.piles[0] = [{"suit": "oros", "rank": 11}]
        play_card(room)
        self.assertTrue(room.in_penalty)
        self.assertEqual(room.penalty_owner, 0)
        self.assertEqual(room.penalty_remaining, 2)

    def test_valid_tap_collects_center(self):
        room = self.make_room()
        room.center = [
            {"suit": "oros", "rank": 7},
            {"suit": "bastos", "rank": 7},
        ]
        room.tapet = True
        resolve_tap(room, 1)
        self.assertEqual(room.phase, "round_result")
        self.assertEqual(room.round_owner, 1)
        self.assertEqual(room.round_kind, "valid")
        self.assertEqual(len(room.piles[1]), 26)

    def test_penalty_card_counts(self):
        self.assertEqual(penalty_count(10), 1)
        self.assertEqual(penalty_count(11), 2)
        self.assertEqual(penalty_count(12), 3)
        self.assertEqual(penalty_count(1), 4)

    def test_false_tap_distributes_cards(self):
        room = self.make_room()
        room.piles[0] = [
            {"suit": "oros", "rank": 4},
            {"suit": "espases", "rank": 9},
        ]
        room.piles[1] = [{"suit": "copes", "rank": 5}]
        punish_false_tap(room, 0)
        self.assertEqual(room.phase, "round_result")
        self.assertEqual(room.round_kind, "false")
        self.assertEqual(len(room.piles[0]), 1)
        self.assertEqual(len(room.piles[1]), 2)


if __name__ == "__main__":
    unittest.main()
