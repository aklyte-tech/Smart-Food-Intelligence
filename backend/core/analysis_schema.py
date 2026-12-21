from .groq_service import GroqAnalysisError


def _text(value, default="Not enough visual information"):
    if isinstance(value, str) and value.strip():
        return value.strip()[:1000]
    return default


def _string_list(value, limit=8):
    if not isinstance(value, list):
        return []
    return [str(item).strip()[:300] for item in value[:limit] if str(item).strip()]


def normalize_analysis(data):
    """Validate and normalize the model's JSON into FREZO's stable API shape."""
    if not isinstance(data, dict):
        raise GroqAnalysisError("The AI response was not a JSON object.")

    score = data.get("visual_quality_score")
    if isinstance(score, bool) or not isinstance(score, (int, float)):
        score = None
    elif not 0 <= score <= 100:
        score = None
    else:
        score = int(round(score))

    grade = data.get("quality_grade")
    allowed_grades = {"Excellent", "Good", "Fair", "Poor", "Unable to assess"}
    if grade not in allowed_grades:
        grade = "Unable to assess"

    stage = data.get("ripeness_stage")
    allowed_stages = {
        "Unripe", "Developing", "Ripe", "Overripe", "Not applicable", "Unable to assess"
    }
    if stage not in allowed_stages:
        stage = "Unable to assess"

    defects = data.get("defect_details", [])
    normalized_defects = []
    if isinstance(defects, list):
        for item in defects[:8]:
            if isinstance(item, dict):
                severity = item.get("severity")
                if severity not in {"Low", "Moderate", "High", "Unclear"}:
                    severity = "Unclear"
                normalized_defects.append({
                    "defect": _text(item.get("defect"), "Unspecified visible issue"),
                    "severity": severity,
                    "location": _text(item.get("location"), "Location not clear"),
                })
            elif isinstance(item, str) and item.strip():
                normalized_defects.append({
                    "defect": item.strip()[:300],
                    "severity": "Unclear",
                    "location": "Location not clear",
                })

    return {
        "food_identified": _text(data.get("food_identified"), "Unable to identify food"),
        "food_category": _text(data.get("food_category"), "Unknown"),
        "visual_quality_score": score,
        "quality_grade": grade,
        "freshness_assessment": _text(data.get("freshness_assessment")),
        "ripeness_stage": stage,
        "ripeness_assessment": _text(data.get("ripeness_assessment")),
        "visible_observations": _string_list(data.get("visible_observations")),
        "defect_details": normalized_defects,
        "visible_defects": _string_list(data.get("visible_defects")),
        "storage_guidance": _string_list(data.get("storage_guidance"), limit=5),
        "suggested_use": _text(data.get("suggested_use")),
        "quality_summary": _text(data.get("quality_summary")),
        "recommendations": _string_list(data.get("recommendations")),
        "confidence": _text(data.get("confidence"), "Not provided"),
        "limitations": _string_list(data.get("limitations"), limit=8),
        "safety_notice": (
            "Visual estimates only. A photo cannot confirm food safety, detect all "
            "contamination or internal spoilage, or determine exact shelf life."
        ),
    }
