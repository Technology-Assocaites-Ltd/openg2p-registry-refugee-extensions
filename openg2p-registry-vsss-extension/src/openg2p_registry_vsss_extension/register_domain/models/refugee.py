from datetime import date
from typing import Optional

from sqlalchemy import Date, Integer, String
from sqlalchemy.orm import Mapped, mapped_column

from openg2p_registry_core.models import (
    G2PRegister,
    G2PRegisterHistory,
    G2PPerson,
    G2PPersonHistory,
)
from openg2p_registry_core.models.g2p_intake_form import G2PIntakeForm
from ..services import G2PRegisterDomainServiceRefugee


class Refugee:
    """
    Example of a refugee record in the G2P registry:

    {
    "first_name": "Amina",
    "last_name": "Example",
    "date_of_birth": "1992-04-18",
    "sex": "female",
    "nationality": "Exampleland",
    "origin_country": "Exampleland",
    "arrival_date": "2024-02-12",
    "registration_date": "2024-02-15",
    "household_size": 4,
    "status": "active",
    "phone_number": "+256700123456",
    "district": "Demo North",
    "county": "Sample County",
    "subcounty": "Example Subcounty",
    "parish": "Mock Parish",
    "village": "Camp Village 1"
    }
    """
    first_name: Mapped[str] = mapped_column(String, nullable=False)
    last_name: Mapped[str] = mapped_column(String, nullable=False)
    date_of_birth: Mapped[date] = mapped_column(Date, nullable=False)
    sex: Mapped[str] = mapped_column(String, nullable=False)
    nationality: Mapped[str] = mapped_column(String, nullable=False)
    origin_country: Mapped[str] = mapped_column(String, nullable=False)
    arrival_date: Mapped[date] = mapped_column(Date, nullable=False)
    registration_date: Mapped[date] = mapped_column(Date, nullable=False)
    household_size: Mapped[int] = mapped_column(Integer, nullable=False)
    status: Mapped[str] = mapped_column(String, nullable=False)
    phone_number: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    district: Mapped[str] = mapped_column(String, nullable=False)
    county: Mapped[str] = mapped_column(String, nullable=False)
    subcounty: Mapped[str] = mapped_column(String, nullable=False)
    parish: Mapped[str] = mapped_column(String, nullable=False)
    village: Mapped[str] = mapped_column(String, nullable=False)


# Put Refugee before G2PPerson so required field overrides win over the
# nullable person fields in the core mixin.
class G2PRegisterRefugee(G2PRegister, Refugee, G2PPerson):
    __tablename__ = "g2p_register_refugees"

    def get_record_name_fields(self) -> str:
        """Return refugee fields used to build record_name."""
        return G2PRegisterDomainServiceRefugee().construct_record_name(self.to_dict())

    def get_search_text_fields(self) -> str:
        """Return refugee fields used to build search_text."""
        return G2PRegisterDomainServiceRefugee().construct_search_text(self.to_dict())


class G2PRegisterHistoryRefugee(G2PRegisterHistory, Refugee, G2PPersonHistory):
    __tablename__ = "g2p_register_history_refugees"


class G2PIntakeFormRefugee(G2PIntakeForm, G2PRegister, Refugee, G2PPerson):
    __tablename__ = "g2p_intake_form_refugees"

    def get_record_name_fields(self) -> str:
        """Return refugee fields used to build record_name."""
        return G2PRegisterDomainServiceRefugee().construct_intake_record_name(
            self.to_dict()
        )

    def get_search_text_fields(self) -> str:
        """Return refugee fields used to build search_text."""
        return G2PRegisterDomainServiceRefugee().construct_search_text(self.to_dict())