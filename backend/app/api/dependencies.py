"""
API dependencies
"""

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer
from sqlalchemy.orm import Session
import structlog

from app.core.database import get_db
from app.core.security import verify_token
from app.crud.user import get_user_by_username
from app.models.user import User

logger = structlog.get_logger()
security = HTTPBearer()


async def get_current_user(
    token: str = Depends(security),
    db: Session = Depends(get_db)
) -> User:
    """Get current user from JWT token"""
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    
    # Extract token from bearer format
    if hasattr(token, 'credentials'):
        token_str = token.credentials
    else:
        token_str = token
    
    username = verify_token(token_str)
    if username is None:
        logger.warning("Invalid token provided")
        raise credentials_exception
    
    user = get_user_by_username(db, username=username)
    if user is None:
        logger.warning("User not found for token", username=username)
        raise credentials_exception
    
    return user


async def get_current_active_user(
    current_user: User = Depends(get_current_user)
) -> User:
    """Get current active user"""
    if not current_user.is_active:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Inactive user"
        )
    return current_user


async def get_current_superuser(
    current_user: User = Depends(get_current_active_user)
) -> User:
    """Get current superuser"""
    if not current_user.is_superuser:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not enough permissions"
        )
    return current_user
