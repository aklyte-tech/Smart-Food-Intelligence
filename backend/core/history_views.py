from django.shortcuts import get_object_or_404
from rest_framework import permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView

from .models import FoodImage
from .serializers import FoodImageSerializer


class FoodImageHistoryView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        queryset = FoodImage.objects.filter(user=request.user).order_by("-uploaded_at")[:100]
        serializer = FoodImageSerializer(queryset, many=True, context={"request": request})
        return Response({"count": len(serializer.data), "results": serializer.data})


class FoodImageDetailView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self, request, image_id):
        return get_object_or_404(FoodImage, pk=image_id, user=request.user)

    def get(self, request, image_id):
        image = self.get_object(request, image_id)
        return Response(FoodImageSerializer(image, context={"request": request}).data)

    def delete(self, request, image_id):
        image = self.get_object(request, image_id)
        if image.image:
            image.image.delete(save=False)
        image.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)
