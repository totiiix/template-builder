# services/resource_service.py - Template for service layer
from sqlalchemy.orm import Session
from typing import List, Optional
import uuid

from src.models.resource import Resource
from src.schemas.resource import ResourceCreate, ResourceUpdate


class ResourceService:
    """Service layer for Resource operations"""

    def __init__(self, db: Session):
        self.db = db

    def get_all(
        self,
        skip: int = 0,
        limit: int = 100,
        search: Optional[str] = None,
        user_id: Optional[str] = None,
    ) -> tuple[List[Resource], int]:
        """
        Get all resources with pagination and optional filtering

        Args:
            skip: Number of records to skip
            limit: Maximum number of records to return
            search: Optional search term
            user_id: Optional user ID filter

        Returns:
            Tuple of (resources, total_count)
        """
        query = self.db.query(Resource)

        # Apply filters
        if search:
            query = query.filter(Resource.name.ilike(f"%{search}%"))

        if user_id:
            query = query.filter(Resource.user_id == user_id)

        # Get total count before pagination
        total = query.count()

        # Apply pagination
        resources = query.offset(skip).limit(limit).all()

        return resources, total

    def get_by_id(self, resource_id: str) -> Optional[Resource]:
        """Get a single resource by ID"""
        return self.db.query(Resource).filter(Resource.id == resource_id).first()

    def get_by_user(self, user_id: str, skip: int = 0, limit: int = 100) -> List[Resource]:
        """Get all resources for a specific user"""
        return (
            self.db.query(Resource)
            .filter(Resource.user_id == user_id)
            .offset(skip)
            .limit(limit)
            .all()
        )

    def create(self, resource_in: ResourceCreate, user_id: str) -> Resource:
        """
        Create a new resource

        Args:
            resource_in: Resource creation data
            user_id: ID of the user creating the resource

        Returns:
            Created resource
        """
        resource = Resource(
            id=str(uuid.uuid4()),
            **resource_in.model_dump(),
            user_id=user_id,
        )

        self.db.add(resource)
        self.db.commit()
        self.db.refresh(resource)

        return resource

    def update(self, resource_id: str, resource_in: ResourceUpdate) -> Optional[Resource]:
        """
        Update a resource

        Args:
            resource_id: ID of the resource to update
            resource_in: Updated resource data

        Returns:
            Updated resource or None if not found
        """
        resource = self.get_by_id(resource_id)
        if not resource:
            return None

        # Update only provided fields
        update_data = resource_in.model_dump(exclude_unset=True)
        for field, value in update_data.items():
            setattr(resource, field, value)

        self.db.commit()
        self.db.refresh(resource)

        return resource

    def delete(self, resource_id: str) -> bool:
        """
        Delete a resource

        Args:
            resource_id: ID of the resource to delete

        Returns:
            True if deleted, False if not found
        """
        resource = self.get_by_id(resource_id)
        if not resource:
            return False

        self.db.delete(resource)
        self.db.commit()

        return True

    def exists(self, resource_id: str) -> bool:
        """Check if a resource exists"""
        return self.db.query(Resource.id).filter(Resource.id == resource_id).first() is not None

    def count_by_user(self, user_id: str) -> int:
        """Get count of resources for a user"""
        return self.db.query(Resource).filter(Resource.user_id == user_id).count()
