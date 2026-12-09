"""Pure helpers for EWMA duration estimates and uncertainty ranges."""
from collections.abc import Sequence
from math import isfinite
from statistics import stdev


def ewma(previous: float, observed: float, alpha: float) -> float:
    """Blend the latest observed duration with the previous estimate."""
    if not all(isfinite(value) for value in (previous, observed, alpha)):
        raise ValueError("EWMA inputs must be finite numbers")
    if previous < 0 or observed < 0:
        raise ValueError("Durations cannot be negative")
    if not 0 < alpha <= 1:
        raise ValueError("alpha must be greater than 0 and at most 1")
    return alpha * observed + (1 - alpha) * previous


def estimate_range(
    estimate_min: float,
    sample_durations_min: Sequence[float],
) -> tuple[float, float]:
    """Return a non-negative one-standard-deviation range, or ±25% when sparse."""
    if not isfinite(estimate_min) or estimate_min < 0:
        raise ValueError("estimate_min must be a finite non-negative number")
    if any(not isfinite(sample) or sample < 0 for sample in sample_durations_min):
        raise ValueError("Sample durations must be finite and non-negative")

    margin = (
        stdev(sample_durations_min)
        if len(sample_durations_min) >= 5
        else estimate_min * 0.25
    )
    return max(0.0, estimate_min - margin), estimate_min + margin
