from typing import Optional

from pydantic import BaseModel, Field


class SiteOut(BaseModel):
    id: str
    name_of_heritage_site: str
    lat: float
    lon: float
    category: str
    image_url: Optional[str] = None
    yt_video: Optional[str] = None
    past_img: Optional[str] = None
    model_3d: Optional[str] = Field(default=None, alias="3d_model")

    model_config = {"populate_by_name": True}


class VerifiedLink(BaseModel):
    title: Optional[str] = None
    url: str
    verified: bool = True


class FactResponse(BaseModel):
    response: str = Field(description="markdown chatbot answer")
    source_link: list[str] = Field(default_factory=list, description="web-verified source URLs")
    source: str = "ai model"
