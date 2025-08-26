from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel

class NotificationBase(BaseModel):
    type: str
    title: str
    message: str
    related_id: Optional[str] = None
    related_type: Optional[str] = None

class NotificationCreate(NotificationBase):
    user_id: str

class NotificationResponse(NotificationBase):
    id: str
    user_id: str
    is_read: bool
    created_at: datetime

class NotificationUpdate(BaseModel):
    is_read: bool

class NotificationListResponse(BaseModel):
    notifications: List[NotificationResponse]
    total: int
    unread_count: int
    page: int
    limit: int

class EmailTemplateBase(BaseModel):
    name: str
    subject: str
    html_template: str
    text_template: Optional[str] = None

class EmailTemplateCreate(EmailTemplateBase):
    pass

class EmailTemplateUpdate(BaseModel):
    name: Optional[str] = None
    subject: Optional[str] = None
    html_template: Optional[str] = None
    text_template: Optional[str] = None
    is_active: Optional[bool] = None

class EmailTemplateResponse(EmailTemplateBase):
    id: str
    is_active: bool
    created_at: datetime
    updated_at: datetime

class EmailLogBase(BaseModel):
    user_id: str
    email_type: str
    recipient_email: str
    subject: str
    content: Optional[str] = None

class EmailLogCreate(EmailLogBase):
    template_id: Optional[str] = None

class EmailLogResponse(EmailLogBase):
    id: str
    template_id: Optional[str]
    status: str
    sent_at: Optional[datetime]
    created_at: datetime

class EmailLogListResponse(BaseModel):
    email_logs: List[EmailLogResponse]
    total: int
    page: int
    limit: int 