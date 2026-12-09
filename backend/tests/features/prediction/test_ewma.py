import pytest

from app.features.prediction.ewma import estimate_range, ewma


def test_ewma_hand_calculation():
    # Simulated history: a 20-minute estimate followed by a 30-minute service.
    # 0.7 * 20 + 0.3 * 30 = 23 minutes.
    assert ewma(previous=20, observed=30, alpha=0.3) == 23


@pytest.mark.parametrize("alpha", [0, -0.1, 1.1])
def test_ewma_rejects_alpha_outside_supported_range(alpha):
    with pytest.raises(ValueError):
        ewma(previous=20, observed=30, alpha=alpha)


def test_estimate_range_uses_twenty_five_percent_with_fewer_than_five_samples():
    # Simulated history has four samples, so use 23 ± (23 * 0.25).
    minimum, maximum = estimate_range(23, [20, 21, 22, 30])

    assert minimum == pytest.approx(17.25)
    assert maximum == pytest.approx(28.75)


def test_estimate_range_uses_sample_standard_deviation_with_five_samples():
    # Simulated durations [10, 20, 30, 40, 50] have sample SD sqrt(250).
    minimum, maximum = estimate_range(30, [10, 20, 30, 40, 50])

    assert minimum == pytest.approx(30 - 250**0.5)
    assert maximum == pytest.approx(30 + 250**0.5)


def test_estimate_range_rejects_negative_estimate():
    with pytest.raises(ValueError):
        estimate_range(-1, [])
