from rest_framework.views import exception_handler
from rest_framework.exceptions import ValidationError
from rest_framework.response import Response
from rest_framework import status


def custom_exception_handler(exc, context):
    """
    Custom exception handler for DRF
    Returns consistent error response format
    """
    response = exception_handler(exc, context)

    if response is not None:
        custom_response_data = {
            "error": True,
            "message": str(exc),
            "details": response.data if response.data else None,
        }
        response.data = custom_response_data

    return response


class APIException(Exception):
    """Base API Exception"""

    status_code = status.HTTP_500_INTERNAL_SERVER_ERROR
    default_detail = "A server error occurred."

    def __init__(self, detail=None, status_code=None):
        if detail is None:
            detail = self.default_detail
        if status_code is not None:
            self.status_code = status_code
        self.detail = detail


class BadRequestException(APIException):
    """400 Bad Request"""

    status_code = status.HTTP_400_BAD_REQUEST
    default_detail = "Bad request."


class UnauthorizedException(APIException):
    """401 Unauthorized"""

    status_code = status.HTTP_401_UNAUTHORIZED
    default_detail = "Unauthorized."


class ForbiddenException(APIException):
    """403 Forbidden"""

    status_code = status.HTTP_403_FORBIDDEN
    default_detail = "Forbidden."


class NotFoundException(APIException):
    """404 Not Found"""

    status_code = status.HTTP_404_NOT_FOUND
    default_detail = "Not found."
