from datetime import datetime
from typing import Optional
from pydantic import BaseModel

class Notification(BaseModel):
    id: str
    user_id: str
    type: str
    title: str
    message: str
    is_read: bool
    related_id: Optional[str]
    related_type: Optional[str]
    created_at: datetime
    updated_at: datetime

class NotificationCreate(BaseModel):
    user_id: str
    type: str
    title: str
    message: str
    related_id: Optional[str] = None
    related_type: Optional[str] = None

class NotificationResponse(BaseModel):
    id: str
    type: str
    title: str
    message: str
    is_read: bool
    related_id: Optional[str]
    related_type: Optional[str]
    created_at: datetime

class EmailTemplate(BaseModel):
    id: str
    name: str
    subject: str
    html_template: str
    text_template: Optional[str]
    is_active: bool
    created_at: datetime
    updated_at: datetime

class EmailTemplateCreate(BaseModel):
    name: str
    subject: str
    html_template: str
    text_template: Optional[str] = None

class EmailTemplateUpdate(BaseModel):
    name: Optional[str] = None
    subject: Optional[str] = None
    html_template: Optional[str] = None
    text_template: Optional[str] = None
    is_active: Optional[bool] = None

class EmailTemplateResponse(BaseModel):
    id: str
    name: str
    subject: str
    html_template: str
    text_template: Optional[str]
    is_active: bool
    created_at: datetime
    updated_at: datetime

class EmailLog(BaseModel):
    id: str
    user_id: str
    template_id: Optional[str]
    email_type: str
    recipient_email: str
    subject: str
    content: Optional[str]
    status: str
    sent_at: Optional[datetime]
    created_at: datetime

class EmailLogCreate(BaseModel):
    user_id: str
    template_id: Optional[str] = None
    email_type: str
    recipient_email: str
    subject: str
    content: Optional[str] = None

class EmailLogResponse(BaseModel):
    id: str
    user_id: str
    template_id: Optional[str]
    email_type: str
    recipient_email: str
    subject: str
    content: Optional[str]
    status: str
    sent_at: Optional[datetime]
    created_at: datetime 