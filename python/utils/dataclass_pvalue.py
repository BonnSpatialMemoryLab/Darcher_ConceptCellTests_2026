from dataclasses import dataclass

@dataclass
class PValue:
    right_tail: float
    left_tail: float
    both_tails: float