from django.conf import settings
from django.contrib import admin
from django.urls import include, path, re_path
from django.views.static import serve

urlpatterns = [
    path('admin/', admin.site.urls),

    # menyambungkan rute utama ke POSsystem
    path('', include('POSsystem.urls')),

    # Melayani file media produk di single-container produksi (Gunicorn)
    re_path(r'^media/(?P<path>.*)$', serve, {'document_root': settings.MEDIA_ROOT}),
]
