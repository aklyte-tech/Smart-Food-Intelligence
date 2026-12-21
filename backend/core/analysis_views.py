from django.utils import timezone
from rest_framework import permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView

from .groq_service import (
    GroqAnalysisError,
    GroqConfigurationError,
    analyze_food_image,
)
from .models import FoodImage
from .analysis_schema import normalize_analysis


class FoodImageAnalyzeView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, image_id):
        try:
            food_image = FoodImage.objects.get(pk=image_id, user=request.user)
        except FoodImage.DoesNotExist:
            return Response(
                {"detail": "Uploaded image was not found."},
                status=status.HTTP_404_NOT_FOUND,
            )

        try:
            result = analyze_food_image(food_image)
        except GroqConfigurationError as exc:
            food_image.analysis_status = FoodImage.AnalysisStatus.FAILED
            food_image.save(update_fields=["analysis_status"])
            return Response({"detail": str(exc)}, status=status.HTTP_503_SERVICE_UNAVAILABLE)
        except GroqAnalysisError as exc:
            food_image.analysis_status = FoodImage.AnalysisStatus.FAILED
            food_image.save(update_fields=["analysis_status"])
            return Response({"detail": str(exc)}, status=status.HTTP_502_BAD_GATEWAY)

        model_used = result.pop("_model", "")
        food_image.analysis_result = result
        food_image.analysis_status = FoodImage.AnalysisStatus.COMPLETED
        food_image.analyzed_at = timezone.now()
        food_image.model_used = model_used
        food_image.save(update_fields=[
            "analysis_result", "analysis_status", "analyzed_at", "model_used"
        ])

        return Response({
            "image_id": food_image.id,
            "analysis_status": food_image.analysis_status,
            "model_used": food_image.model_used,
            "analyzed_at": food_image.analyzed_at,
            "analysis": food_image.analysis_result,
        }, status=status.HTTP_200_OK)
