"""Export toàn bộ Pydantic v2 Schemas cho CineMate."""

from app.schemas.auth import (
    TokenResponse,
    UserLoginRequest,
    UserRegisterRequest,
    UserResponse,
    UserRoleUpdateRequest,
)
from app.schemas.chat import (
    ChatAskRequest,
    ChatAskResponse,
    ChatMessageResponse,
    ChatSessionDetailResponse,
)
from app.schemas.movie import (
    GenreResponse,
    MovieCreateRequest,
    MovieListResponse,
    MovieResponse,
    MovieUpdateRequest,
)
from app.schemas.review import (
    ReviewCreateRequest,
    ReviewModerationRequest,
    ReviewResponse,
    ReviewUpdateRequest,
    ReviewVoteRequest,
)
from app.schemas.showtime import (
    CinemaCreateRequest,
    CinemaResponse,
    ShowtimeCreateRequest,
    ShowtimeResponse,
    TheaterCreateRequest,
    TheaterResponse,
)
from app.schemas.stats import (
    ChatbotAuditItem,
    RatingDistributionItem,
    StatsOverviewResponse,
    TopMovieStatItem,
)

__all__ = [
    "TokenResponse",
    "UserLoginRequest",
    "UserRegisterRequest",
    "UserResponse",
    "UserRoleUpdateRequest",
    "ChatAskRequest",
    "ChatAskResponse",
    "ChatMessageResponse",
    "ChatSessionDetailResponse",
    "GenreResponse",
    "MovieCreateRequest",
    "MovieListResponse",
    "MovieResponse",
    "MovieUpdateRequest",
    "ReviewCreateRequest",
    "ReviewModerationRequest",
    "ReviewResponse",
    "ReviewUpdateRequest",
    "ReviewVoteRequest",
    "CinemaCreateRequest",
    "CinemaResponse",
    "ShowtimeCreateRequest",
    "ShowtimeResponse",
    "TheaterCreateRequest",
    "TheaterResponse",
    "ChatbotAuditItem",
    "RatingDistributionItem",
    "StatsOverviewResponse",
    "TopMovieStatItem",
]
