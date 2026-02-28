from django.shortcuts import render

from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from .clips_engine import get_recommendations


@api_view(['POST'])
def analyze(request):
    try:
        result = get_recommendations(request.data)
        return Response(result)
    except Exception as e:
        return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)