from django.conf import settings
from django.db import models


def food_image_upload_path(instance, filename):
    return f"food_uploads/user_{instance.user_id}/{filename}"


class FoodImage(models.Model):
    class AnalysisStatus(models.TextChoices):
        NOT_ANALYZED = "not_analyzed", "Not analyzed"
        COMPLETED = "completed", "Completed"
        FAILED = "failed", "Failed"

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="food_images",
    )
    image = models.ImageField(upload_to=food_image_upload_path)
    original_name = models.CharField(max_length=255, blank=True)
    uploaded_at = models.DateTimeField(auto_now_add=True)

    analysis_result = models.JSONField(null=True, blank=True)
    analysis_status = models.CharField(
        max_length=20,
        choices=AnalysisStatus.choices,
        default=AnalysisStatus.NOT_ANALYZED,
    )
    analyzed_at = models.DateTimeField(null=True, blank=True)
    model_used = models.CharField(max_length=100, blank=True)

    class Meta:
        ordering = ["-uploaded_at"]

    def __str__(self):
        return f"Food image #{self.pk} by user #{self.user_id}"
