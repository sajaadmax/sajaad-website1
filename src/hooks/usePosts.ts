/**
 * Posts hook for managing blog posts and content
 */

'use client';

import { useState, useEffect, useCallback } from 'react';
import { apiClient, Post } from '@/lib/api';

interface UsePostsOptions {
  publishedOnly?: boolean;
  limit?: number;
  autoFetch?: boolean;
}

interface PostsState {
  posts: Post[];
  total: number;
  page: number;
  pages: number;
  loading: boolean;
  error: string | null;
}

export const usePosts = (options: UsePostsOptions = {}) => {
  const { publishedOnly = true, limit = 10, autoFetch = true } = options;

  const [state, setState] = useState<PostsState>({
    posts: [],
    total: 0,
    page: 1,
    pages: 0,
    loading: false,
    error: null,
  });

  const fetchPosts = useCallback(
    async (skip = 0) => {
      try {
        setState(prev => ({ ...prev, loading: true, error: null }));

        const response = await apiClient.getPosts(skip, limit, publishedOnly);

        setState(prev => ({
          ...prev,
          posts: response.posts,
          total: response.total,
          page: response.page,
          pages: response.pages,
          loading: false,
        }));
      } catch (error) {
        setState(prev => ({
          ...prev,
          loading: false,
          error:
            error instanceof Error ? error.message : 'Failed to fetch posts',
        }));
      }
    },
    [limit, publishedOnly]
  );

  const loadMore = useCallback(async () => {
    try {
      setState(prev => ({ ...prev, loading: true, error: null }));

      const skip = state.posts.length;
      const response = await apiClient.getPosts(skip, limit, publishedOnly);

      setState(prev => ({
        ...prev,
        posts: [...prev.posts, ...response.posts],
        total: response.total,
        page: response.page,
        pages: response.pages,
        loading: false,
      }));
    } catch (error) {
      setState(prev => ({
        ...prev,
        loading: false,
        error:
          error instanceof Error ? error.message : 'Failed to load more posts',
      }));
    }
  }, [state.posts.length, limit, publishedOnly]);

  const refresh = useCallback(() => {
    fetchPosts(0);
  }, [fetchPosts]);

  useEffect(() => {
    if (autoFetch) {
      fetchPosts(0);
    }
  }, [fetchPosts, autoFetch]);

  return {
    ...state,
    fetchPosts,
    loadMore,
    refresh,
    hasMore: state.posts.length < state.total,
  };
};

export const usePost = (postId?: number, slug?: string) => {
  const [post, setPost] = useState<Post | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchPost = useCallback(async () => {
    if (!postId && !slug) return;

    try {
      setLoading(true);
      setError(null);

      let fetchedPost: Post;
      if (slug) {
        fetchedPost = await apiClient.getPostBySlug(slug);
      } else if (postId) {
        fetchedPost = await apiClient.getPost(postId);
      } else {
        throw new Error('Either postId or slug must be provided');
      }

      setPost(fetchedPost);
    } catch (error) {
      setError(error instanceof Error ? error.message : 'Failed to fetch post');
    } finally {
      setLoading(false);
    }
  }, [postId, slug]);

  useEffect(() => {
    fetchPost();
  }, [fetchPost]);

  return {
    post,
    loading,
    error,
    refetch: fetchPost,
  };
};

export const useMyPosts = () => {
  const [posts, setPosts] = useState<Post[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchMyPosts = useCallback(async (skip = 0, limit = 10) => {
    try {
      setLoading(true);
      setError(null);

      const myPosts = await apiClient.getMyPosts(skip, limit);
      setPosts(myPosts);
    } catch (error) {
      setError(
        error instanceof Error ? error.message : 'Failed to fetch posts'
      );
    } finally {
      setLoading(false);
    }
  }, []);

  const createPost = useCallback(async (postData: Partial<Post>) => {
    try {
      setLoading(true);
      setError(null);

      const newPost = await apiClient.createPost(postData);
      setPosts(prev => [newPost, ...prev]);

      return newPost;
    } catch (error) {
      setError(
        error instanceof Error ? error.message : 'Failed to create post'
      );
      throw error;
    } finally {
      setLoading(false);
    }
  }, []);

  const updatePost = useCallback(
    async (postId: number, postData: Partial<Post>) => {
      try {
        setLoading(true);
        setError(null);

        const updatedPost = await apiClient.updatePost(postId, postData);
        setPosts(prev =>
          prev.map(post => (post.id === postId ? updatedPost : post))
        );

        return updatedPost;
      } catch (error) {
        setError(
          error instanceof Error ? error.message : 'Failed to update post'
        );
        throw error;
      } finally {
        setLoading(false);
      }
    },
    []
  );

  const deletePost = useCallback(async (postId: number) => {
    try {
      setLoading(true);
      setError(null);

      await apiClient.deletePost(postId);
      setPosts(prev => prev.filter(post => post.id !== postId));
    } catch (error) {
      setError(
        error instanceof Error ? error.message : 'Failed to delete post'
      );
      throw error;
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchMyPosts();
  }, [fetchMyPosts]);

  return {
    posts,
    loading,
    error,
    fetchMyPosts,
    createPost,
    updatePost,
    deletePost,
  };
};

export default usePosts;
