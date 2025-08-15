"""
Post CRUD operations
"""

from typing import List, Optional
from sqlalchemy.orm import Session
from slugify import slugify
from datetime import datetime

from app.models.post import Post
from app.schemas.post import PostCreate, PostUpdate


def get_post(db: Session, post_id: int) -> Optional[Post]:
    """Get post by ID"""
    return db.query(Post).filter(Post.id == post_id).first()


def get_post_by_slug(db: Session, slug: str) -> Optional[Post]:
    """Get post by slug"""
    return db.query(Post).filter(Post.slug == slug).first()


def get_posts(
    db: Session, 
    skip: int = 0, 
    limit: int = 100, 
    published_only: bool = True
) -> List[Post]:
    """Get multiple posts"""
    query = db.query(Post)
    
    if published_only:
        query = query.filter(Post.is_published == True)
    
    return query.order_by(Post.created_at.desc()).offset(skip).limit(limit).all()


def get_posts_by_author(
    db: Session, 
    author_id: int, 
    skip: int = 0, 
    limit: int = 100
) -> List[Post]:
    """Get posts by author"""
    return (
        db.query(Post)
        .filter(Post.author_id == author_id)
        .order_by(Post.created_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )


def get_featured_posts(db: Session, limit: int = 5) -> List[Post]:
    """Get featured posts"""
    return (
        db.query(Post)
        .filter(Post.is_featured == True, Post.is_published == True)
        .order_by(Post.created_at.desc())
        .limit(limit)
        .all()
    )


def create_post(db: Session, post_create: PostCreate, author_id: int) -> Post:
    """Create new post"""
    # Generate slug from title
    base_slug = slugify(post_create.title)
    slug = base_slug
    counter = 1
    
    # Ensure slug is unique
    while get_post_by_slug(db, slug=slug):
        slug = f"{base_slug}-{counter}"
        counter += 1
    
    db_post = Post(
        title=post_create.title,
        slug=slug,
        content=post_create.content,
        excerpt=post_create.excerpt,
        featured_image=post_create.featured_image,
        meta_title=post_create.meta_title,
        meta_description=post_create.meta_description,
        is_published=post_create.is_published,
        is_featured=post_create.is_featured,
        author_id=author_id,
        published_at=datetime.utcnow() if post_create.is_published else None,
    )
    
    db.add(db_post)
    db.commit()
    db.refresh(db_post)
    return db_post


def update_post(db: Session, db_obj: Post, obj_in: PostUpdate) -> Post:
    """Update post"""
    obj_data = obj_in.dict(exclude_unset=True)
    
    # Update slug if title changed
    if "title" in obj_data:
        base_slug = slugify(obj_data["title"])
        slug = base_slug
        counter = 1
        
        # Ensure slug is unique (excluding current post)
        while True:
            existing_post = get_post_by_slug(db, slug=slug)
            if not existing_post or existing_post.id == db_obj.id:
                break
            slug = f"{base_slug}-{counter}"
            counter += 1
        
        obj_data["slug"] = slug
    
    # Set published_at if publishing for the first time
    if "is_published" in obj_data and obj_data["is_published"] and not db_obj.published_at:
        obj_data["published_at"] = datetime.utcnow()
    
    for field, value in obj_data.items():
        setattr(db_obj, field, value)
    
    db.add(db_obj)
    db.commit()
    db.refresh(db_obj)
    return db_obj


def delete_post(db: Session, post_id: int) -> None:
    """Delete post"""
    db_post = db.query(Post).filter(Post.id == post_id).first()
    if db_post:
        db.delete(db_post)
        db.commit()


def publish_post(db: Session, post_id: int) -> Optional[Post]:
    """Publish post"""
    db_post = get_post(db, post_id=post_id)
    if db_post:
        db_post.is_published = True
        if not db_post.published_at:
            db_post.published_at = datetime.utcnow()
        db.add(db_post)
        db.commit()
        db.refresh(db_post)
    return db_post


def unpublish_post(db: Session, post_id: int) -> Optional[Post]:
    """Unpublish post"""
    db_post = get_post(db, post_id=post_id)
    if db_post:
        db_post.is_published = False
        db.add(db_post)
        db.commit()
        db.refresh(db_post)
    return db_post
