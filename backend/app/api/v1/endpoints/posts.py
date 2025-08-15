"""
Post management endpoints
"""

from typing import Any, List
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
import structlog

from app.core.database import get_db
from app.models.user import User
from app.schemas.post import Post, PostCreate, PostUpdate, PostList
from app.crud.post import (
    create_post, get_posts, get_post, get_post_by_slug,
    update_post, delete_post, get_posts_by_author
)
from app.api.dependencies import get_current_active_user

logger = structlog.get_logger()
router = APIRouter()


@router.get("/", response_model=PostList)
async def read_posts(
    skip: int = Query(0, ge=0),
    limit: int = Query(10, ge=1, le=100),
    published_only: bool = Query(True),
    db: Session = Depends(get_db)
) -> Any:
    """Retrieve posts"""
    posts = get_posts(
        db, skip=skip, limit=limit, published_only=published_only
    )
    total = len(posts)  # In production, you'd want a proper count query
    
    return {
        "posts": posts,
        "total": total,
        "page": (skip // limit) + 1,
        "per_page": limit,
        "pages": (total + limit - 1) // limit
    }


@router.post("/", response_model=Post)
async def create_post_endpoint(
    post_in: PostCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
) -> Any:
    """Create new post"""
    post = create_post(db, post_create=post_in, author_id=current_user.id)
    logger.info("Post created", title=post.title, author=current_user.username)
    return post


@router.get("/my-posts", response_model=List[Post])
async def read_my_posts(
    skip: int = Query(0, ge=0),
    limit: int = Query(10, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
) -> Any:
    """Get current user's posts"""
    posts = get_posts_by_author(
        db, author_id=current_user.id, skip=skip, limit=limit
    )
    return posts


@router.get("/slug/{slug}", response_model=Post)
async def read_post_by_slug(
    slug: str,
    db: Session = Depends(get_db)
) -> Any:
    """Get post by slug"""
    post = get_post_by_slug(db, slug=slug)
    if not post:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    # Only show published posts to non-authors
    if not post.is_published:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    return post


@router.get("/{post_id}", response_model=Post)
async def read_post(
    post_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
) -> Any:
    """Get post by ID"""
    post = get_post(db, post_id=post_id)
    if not post:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    # Users can only see their own unpublished posts
    if not post.is_published and post.author_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    return post


@router.put("/{post_id}", response_model=Post)
async def update_post_endpoint(
    post_id: int,
    post_in: PostUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
) -> Any:
    """Update post"""
    post = get_post(db, post_id=post_id)
    if not post:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    # Only author or admin can update
    if post.author_id != current_user.id and not current_user.is_superuser:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not enough permissions"
        )
    
    post = update_post(db, db_obj=post, obj_in=post_in)
    logger.info("Post updated", title=post.title, author=current_user.username)
    return post


@router.delete("/{post_id}")
async def delete_post_endpoint(
    post_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
) -> Any:
    """Delete post"""
    post = get_post(db, post_id=post_id)
    if not post:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    # Only author or admin can delete
    if post.author_id != current_user.id and not current_user.is_superuser:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not enough permissions"
        )
    
    delete_post(db, post_id=post_id)
    logger.info("Post deleted", title=post.title, author=current_user.username)
    
    return {"message": "Post deleted successfully"}
