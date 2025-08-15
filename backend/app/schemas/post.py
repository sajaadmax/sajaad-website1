"""
Post Pydantic schemas
"""

from typing import Optional
from datetime import datetime
from pydantic import BaseModel, validator


class PostBase(BaseModel):
    """Base post schema"""
    title: str
    content: str
    excerpt: Optional[str] = None
    featured_image: Optional[str] = None
    meta_title: Optional[str] = None
    meta_description: Optional[str] = None
    is_published: bool = False
    is_featured: bool = False


class PostCreate(PostBase):
    """Schema for creating a post"""
    
    @validator('title')
    def validate_title(cls, v):
        if len(v.strip()) < 3:
            raise ValueError('Title must be at least 3 characters long')
        return v.strip()
    
    @validator('content')
    def validate_content(cls, v):
        if len(v.strip()) < 10:
            raise ValueError('Content must be at least 10 characters long')
        return v.strip()


class PostUpdate(BaseModel):
    """Schema for updating a post"""
    title: Optional[str] = None
    content: Optional[str] = None
    excerpt: Optional[str] = None
    featured_image: Optional[str] = None
    meta_title: Optional[str] = None
    meta_description: Optional[str] = None
    is_published: Optional[bool] = None
    is_featured: Optional[bool] = None


class PostInDBBase(PostBase):
    """Base schema for post in database"""
    id: int
    slug: str
    author_id: int
    created_at: datetime
    updated_at: Optional[datetime]
    published_at: Optional[datetime]
    
    class Config:
        from_attributes = True


class Post(PostInDBBase):
    """Schema for post response"""
    pass


class PostWithAuthor(Post):
    """Schema for post with author information"""
    author: Optional[dict] = None


class PostList(BaseModel):
    """Schema for post list response"""
    posts: list[Post]
    total: int
    page: int
    per_page: int
    pages: int
