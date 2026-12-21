from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework import status


@api_view(["GET"])
@permission_classes([AllowAny])
def health_check(request):
    return Response(
        {
            "success": True,
            "project": "FREZO",
            "message": "FREZO Backend is running successfully!",
            "version": "1.0.0",
            "status": "healthy",
        },
        status=status.HTTP_200_OK,
    )
