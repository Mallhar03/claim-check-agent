"""
contracts.py — ClaimCheck cross-layer interface definitions.
All layers import from here. Never redefine these shapes elsewhere.
If you change a signature here, notify the owner of every affected layer.
"""

from dataclasses import dataclass, field
from typing import Optional
from enum import Enum


class FeatureTag(str, Enum):
    COOLING      = "cooling"
    NOISE        = "noise"
    POWER        = "power"
    DURABILITY   = "durability"
    INSTALLATION = "installation"
    SERVICE      = "service"
    RELIABILITY  = "reliability"
    VALUE        = "value"


class Sentiment(str, Enum):
    POSITIVE = "positive"
    NEGATIVE = "negative"
    MIXED    = "mixed"
    NONE     = "none"  # review mentions no scoreable feature


@dataclass
class Review:
    """Raw review as ingested by the scraper layer."""
    review_id:        str
    product_id:       str
    platform:         str          # "amazon" | "flipkart"
    review_text:      str
    rating:           float        # 1.0–5.0
    purchase_date:    Optional[str]  # ISO8601 or None if unavailable
    review_date:      str           # ISO8601
    months_since_purchase: Optional[int]  # computed by scraper; None if unknown


@dataclass
class FeatureSentiment:
    """Output of NLP layer for one feature mention in one review."""
    review_id:   str
    product_id:  str
    feature:     FeatureTag
    sentiment:   Sentiment
    confidence:  float       # 0.0–1.0; flag as low-confidence if < 0.6
    month_bucket: Optional[int]  # M1, M3, M6, M9, M12, M18 — None if unknown


@dataclass
class MonthlyFeatureScore:
    """Output of decay layer — aggregated sentiment score for one feature in one month."""
    product_id:    str
    feature:       FeatureTag
    month_bucket:  int         # 1, 3, 6, 9, 12, 18
    cis_score:     float       # 0–100
    review_count:  int
    low_confidence: bool       # True if review_count < 10


@dataclass
class DecayAlert:
    """Fired by alert pipeline when 2-sigma decay is detected."""
    product_id:   str
    feature:      FeatureTag
    detected_at_month: int
    score_before: float
    score_after:  float
    drop_points:  float
