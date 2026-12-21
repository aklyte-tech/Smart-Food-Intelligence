from django.urls import path
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView

from .views import health_check
from .auth_views import RegisterView, CurrentUserView, ProfileView
from .upload_views import FoodImageUploadView
from .analysis_views import FoodImageAnalyzeView
from .history_views import FoodImageHistoryView, FoodImageDetailView

urlpatterns = [
    path("health/", health_check, name="health-check"),
    path("auth/register/", RegisterView.as_view(), name="auth-register"),
    path("auth/login/", TokenObtainPairView.as_view(), name="token_obtain_pair"),
    path("auth/refresh/", TokenRefreshView.as_view(), name="token_refresh"),
    path("auth/me/", CurrentUserView.as_view(), name="current-user"),
    path("profile/", ProfileView.as_view(), name="profile"),
    path("food-images/upload/", FoodImageUploadView.as_view(), name="food-image-upload"),
    path("food-images/history/", FoodImageHistoryView.as_view(), name="food-image-history"),
    path("food-images/<int:image_id>/", FoodImageDetailView.as_view(), name="food-image-detail"),
    path("food-images/<int:image_id>/analyze/", FoodImageAnalyzeView.as_view(), name="food-image-analyze"),
]
