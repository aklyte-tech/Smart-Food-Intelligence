from django.test import TestCase
from django.urls import reverse

class HealthCheckTests(TestCase):
    def test_health_endpoint_returns_healthy_status(self):
        response = self.client.get(reverse("health-check"))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["status"], "healthy")

from django.contrib.auth import get_user_model
from django.core.files.uploadedfile import SimpleUploadedFile
from rest_framework.test import APITestCase
from rest_framework import status
from .models import FoodImage


class FoodImageHistoryTests(APITestCase):
    def setUp(self):
        user_model = get_user_model()
        self.user = user_model.objects.create_user(username="historyuser", password="TestPass123!")
        self.other_user = user_model.objects.create_user(username="otheruser", password="TestPass123!")
        self.client.force_authenticate(user=self.user)
        self.food_image = FoodImage.objects.create(
            user=self.user,
            image=SimpleUploadedFile("apple.jpg", b"test-image", content_type="image/jpeg"),
            original_name="apple.jpg",
            analysis_result={"food_identified": "Apple", "visual_quality_score": 90},
            analysis_status=FoodImage.AnalysisStatus.COMPLETED,
        )

    def test_history_only_returns_current_users_images(self):
        FoodImage.objects.create(
            user=self.other_user,
            image=SimpleUploadedFile("orange.jpg", b"other-image", content_type="image/jpeg"),
            original_name="orange.jpg",
        )
        response = self.client.get("/api/food-images/history/")
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data["count"], 1)
        self.assertEqual(response.data["results"][0]["id"], self.food_image.id)

    def test_user_cannot_view_another_users_image(self):
        other_image = FoodImage.objects.create(
            user=self.other_user,
            image=SimpleUploadedFile("pear.jpg", b"other-image", content_type="image/jpeg"),
            original_name="pear.jpg",
        )
        response = self.client.get(f"/api/food-images/{other_image.id}/")
        self.assertEqual(response.status_code, status.HTTP_404_NOT_FOUND)

    def test_user_can_delete_own_image(self):
        response = self.client.delete(f"/api/food-images/{self.food_image.id}/")
        self.assertEqual(response.status_code, status.HTTP_204_NO_CONTENT)
        self.assertFalse(FoodImage.objects.filter(pk=self.food_image.id).exists())


class FoodImageUploadValidationTests(APITestCase):
    def setUp(self):
        self.user = get_user_model().objects.create_user(
            username="uploaduser", password="TestPass123!"
        )
        self.client.force_authenticate(user=self.user)

    def test_rejects_unsupported_file_type(self):
        response = self.client.post(
            "/api/food-images/upload/",
            {"image": SimpleUploadedFile("notes.txt", b"plain text", content_type="text/plain")},
            format="multipart",
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn("image", response.data)

    def test_rejects_image_over_ten_megabytes(self):
        response = self.client.post(
            "/api/food-images/upload/",
            {"image": SimpleUploadedFile("large.jpg", b"x" * (10 * 1024 * 1024 + 1), content_type="image/jpeg")},
            format="multipart",
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_history_requires_authentication(self):
        self.client.force_authenticate(user=None)
        response = self.client.get("/api/food-images/history/")
        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)
