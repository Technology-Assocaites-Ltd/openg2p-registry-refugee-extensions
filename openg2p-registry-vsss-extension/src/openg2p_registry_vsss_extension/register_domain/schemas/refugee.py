from datetime import date
from typing import Optional

from openg2p_registry_core.schemas import (
    G2PIntakeFormSchemaBase,
    G2PPersonHistorySchema,
    G2PPersonSchema,
    G2PRegisterBaseSchema,
    G2PRegisterHistorySchema,
)


class G2PRegisterSchemaRefugee(G2PRegisterBaseSchema, G2PPersonSchema):
    first_name: str
    last_name: str
    date_of_birth: date
    sex: str
    nationality: str
    origin_country: str
    arrival_date: date
    registration_date: date
    household_size: int
    status: str
    phone_number: Optional[str] = None
    district: str
    county: str
    subcounty: str
    parish: str
    village: str


class G2PIntakeFormSchemaRefugee(
    G2PIntakeFormSchemaBase, G2PRegisterSchemaRefugee
):
    pass


class G2PRegisterHistorySchemaRefugee(
    G2PRegisterHistorySchema, G2PPersonHistorySchema
):
    first_name: Optional[str] = None
    last_name: Optional[str] = None
    date_of_birth: Optional[date] = None
    sex: Optional[str] = None
    nationality: Optional[str] = None
    origin_country: Optional[str] = None
    arrival_date: Optional[date] = None
    registration_date: Optional[date] = None
    household_size: Optional[int] = None
    status: Optional[str] = None
    phone_number: Optional[str] = None
    district: Optional[str] = None
    county: Optional[str] = None
    subcounty: Optional[str] = None
    parish: Optional[str] = None
    village: Optional[str] = None
