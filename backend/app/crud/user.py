"""
User CRUD operations
"""

from typing import List, Optional
from sqlalchemy.orm import Session
from sqlalchemy import or_

from app.models.user import User
from app.schemas.user import UserCreate, UserUpdate
from app.core.security import get_password_hash


def get_user(db: Session, user_id: int) -> Optional[User]:
    """Get user by ID"""
    return db.query(User).filter(User.id == user_id).first()


def get_user_by_email(db: Session, email: str) -> Optional[User]:
    """Get user by email"""
    return db.query(User).filter(User.email == email).first()


def get_user_by_username(db: Session, username: str) -> Optional[User]:
    """Get user by username"""
    return db.query(User).filter(User.username == username).first()


def get_user_by_username_or_email(db: Session, identifier: str) -> Optional[User]:
    """Get user by username or email"""
    return db.query(User).filter(
        or_(User.username == identifier, User.email == identifier)
    ).first()


def get_users(db: Session, skip: int = 0, limit: int = 100) -> List[User]:
    """Get multiple users"""
    return db.query(User).offset(skip).limit(limit).all()


def create_user(db: Session, user_create: UserCreate) -> User:
    """Create new user"""
    hashed_password = get_password_hash(user_create.password)
    
    db_user = User(
        email=user_create.email,
        username=user_create.username,
        full_name=user_create.full_name,
        hashed_password=hashed_password,
        bio=user_create.bio,
        avatar_url=user_create.avatar_url,
    )
    
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user


def update_user(db: Session, db_obj: User, obj_in: UserUpdate) -> User:
    """Update user"""
    obj_data = obj_in.dict(exclude_unset=True)
    
    for field, value in obj_data.items():
        setattr(db_obj, field, value)
    
    db.add(db_obj)
    db.commit()
    db.refresh(db_obj)
    return db_obj


def delete_user(db: Session, user_id: int) -> None:
    """Delete user"""
    db_user = db.query(User).filter(User.id == user_id).first()
    if db_user:
        db.delete(db_user)
        db.commit()


def activate_user(db: Session, user_id: int) -> Optional[User]:
    """Activate user"""
    db_user = get_user(db, user_id=user_id)
    if db_user:
        db_user.is_active = True
        db.add(db_user)
        db.commit()
        db.refresh(db_user)
    return db_user


def deactivate_user(db: Session, user_id: int) -> Optional[User]:
    """Deactivate user"""
    db_user = get_user(db, user_id=user_id)
    if db_user:
        db_user.is_active = False
        db.add(db_user)
        db.commit()
        db.refresh(db_user)
    return db_user
