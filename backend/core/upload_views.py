from rest_framework import generics, permissions
from .models import FoodImage
from .serializers import FoodImageSerializer


class FoodImageUploadView(generics.CreateAPIView):
    serializer_class = FoodImageSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return FoodImage.objects.filter(user=self.request.user)

    def perform_create(self, serializer):
        uploaded = self.request.FILES["image"]
        serializer.save(user=self.request.user, original_name=uploaded.name)
