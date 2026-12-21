import base64
import json
import os

import requests
from django.conf import settings


GROQ_CHAT_COMPLETIONS_URL = "https://api.groq.com/openai/v1/chat/completions"
DEFAULT_VISION_MODEL = "qwen/qwen3.8-27b"


class GroqConfigurationError(Exception):
    pass


class GroqAnalysisError(Exception):
    pass


def analyze_food_image(food_image):
    api_key = os.getenv("GROQ_API_KEY", "").strip()
    if not api_key:
        raise GroqConfigurationError(
            "GROQ_API_KEY is missing. Add it to backend/.env and restart Django."
        )

    model = os.getenv("GROQ_VISION_MODEL", DEFAULT_VISION_MODEL).strip()
    if not food_image.image:
        raise GroqAnalysisError("The uploaded image file could not be found.")

    image_path = food_image.image.path
    try:
        with open(image_path, "rb") as image_file:
            image_bytes = image_file.read()
    except OSError as exc:
        raise GroqAnalysisError("Could not read the uploaded image.") from exc

    if not image_bytes:
        raise GroqAnalysisError("The uploaded image is empty.")
    if len(image_bytes) > 10 * 1024 * 1024:
        raise GroqAnalysisError("Image is too large for analysis. Maximum size is 10 MB.")

    mime_type = getattr(food_image.image.file, "content_type", None)
    if not mime_type:
        extension = food_image.image.name.lower().rsplit(".", 1)[-1]
        mime_type = {
            "jpg": "image/jpeg",
            "jpeg": "image/jpeg",
            "png": "image/png",
            "webp": "image/webp",
        }.get(extension, "image/jpeg")

    encoded_image = base64.b64encode(image_bytes).decode("ascii")
    data_url = f"data:{mime_type};base64,{encoded_image}"

    prompt = (
        "You are FREZO, a careful food quality observation assistant. Assess only what is "
        "visibly supported by this image. Return exactly one JSON object with these keys: "
        "food_identified (string), food_category (string), visual_quality_score (integer 0-100 "
        "or null), quality_grade (one of Excellent, Good, Fair, Poor, Unable to assess), "
        "freshness_assessment (string), ripeness_stage (one of Unripe, Developing, Ripe, "
        "Overripe, Not applicable, Unable to assess), ripeness_assessment (string), "
        "visible_observations (array of strings), defect_details (array of objects with "
        "defect, severity [Low, Moderate, High, Unclear], and location), visible_defects "
        "(array of strings), storage_guidance (array of strings), suggested_use (string), "
        "quality_summary (string), recommendations (array of strings), confidence (string), "
        "limitations (array of strings). "
        "The visual_quality_score is a subjective appearance score, NOT a laboratory or "
        "food-safety score. Do not infer internal condition from external appearance. "
        "Do not claim to detect bacteria, toxins, pesticides, chemical contamination, "
        "or foodborne pathogens. Do not determine whether food is safe to eat or give an "
        "exact shelf life. Do not invent nutrition facts or medical advice. For packaged "
        "food, do not infer expiry date unless readable in the image. If the image is not "
        "food, unclear, obstructed, or poorly lit, say so and use null score and "
        "'Unable to assess' grade/stage where appropriate. Keep advice practical and "
        "conservative. JSON only."
    )

    payload = {
        "model": model,
        "messages": [{
            "role": "user",
            "content": [
                {"type": "text", "text": prompt},
                {"type": "image_url", "image_url": {"url": data_url, "detail": "auto"}},
            ],
        }],
        "temperature": 0.2,
        "max_completion_tokens": 1200,
        "response_format": {"type": "json_object"},
    }
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
    }

    try:
        response = requests.post(
            GROQ_CHAT_COMPLETIONS_URL,
            headers=headers,
            json=payload,
            timeout=90,
        )
    except requests.Timeout as exc:
        raise GroqAnalysisError("Groq analysis timed out. Please try again.") from exc
    except requests.RequestException as exc:
        raise GroqAnalysisError("Could not connect to Groq. Check your internet connection.") from exc

    if response.status_code == 401:
        raise GroqConfigurationError("Groq rejected the API key. Check GROQ_API_KEY in backend/.env.")
    if response.status_code == 429:
        raise GroqAnalysisError("Groq rate limit or quota reached. Please try again later.")
    if response.status_code >= 400:
        try:
            detail = response.json().get("error", {}).get("message", "")
        except (ValueError, AttributeError):
            detail = ""
        raise GroqAnalysisError(
            f"Groq API error ({response.status_code}). {detail[:400]}".strip()
        )

    try:
        body = response.json()
        content = body["choices"][0]["message"]["content"]
        result = json.loads(content)
    except (ValueError, KeyError, IndexError, TypeError) as exc:
        raise GroqAnalysisError("Groq returned an unreadable analysis response. Please retry.") from exc

    if not isinstance(result, dict):
        raise GroqAnalysisError("Groq returned an unexpected analysis format.")

    # Keep the returned model identifier with the persisted result for traceability.
    result["_model"] = model
    return result
