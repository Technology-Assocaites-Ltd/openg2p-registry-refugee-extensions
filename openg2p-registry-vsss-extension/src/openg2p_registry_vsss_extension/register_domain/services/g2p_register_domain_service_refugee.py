import logging

from openg2p_registry_core.services import G2PRegisterDomainService

from .domain_validation_utils import (
    duplicate_key,
    fallback_record_name,
    validation_error,
)

_logger = logging.getLogger("g2p-register-domain-service")


class G2PRegisterDomainServiceRefugee(G2PRegisterDomainService):
    async def validate_domain_attributes(self, records: list[dict]):
        self._validate_no_duplicate_refugee(records)

    def _validate_no_duplicate_refugee(self, records: list[dict]) -> None:
        seen: set[tuple] = set()
        fields = ("first_name", "last_name", "date_of_birth", "sex")
        for record in records:
            normalized = duplicate_key(record, fields)
            if normalized is None:
                continue
            if normalized in seen:
                validation_error(
                    "Duplicate refugee entries are not allowed for the same name, date of birth, and sex"
                )
            seen.add(normalized)

    def construct_search_text(self, payload: dict, extra: list[str] = None) -> str:
        _logger.info("Constructing search text for refugee")

        keys = [
            "first_name",
            "last_name",
            "date_of_birth",
            "sex",
            "nationality",
            "origin_country",
            "arrival_date",
            "registration_date",
            "household_size",
            "status",
            "phone_number",
            "district",
            "county",
            "subcounty",
            "parish",
            "village",
        ]
        search_text = []
        if extra:
            search_text.extend(
                str(value).strip() for value in extra if str(value).strip()
            )
        search_text.extend(
            str(payload.get(key) or "").strip()
            for key in keys
            if str(payload.get(key) or "").strip()
        )

        return " ".join(search_text).strip()

    def construct_record_name(self, payload: dict, extra: list[str] = None) -> str:
        _logger.info("Constructing record name for refugee")

        keys = ["first_name", "last_name", "date_of_birth", "sex"]
        record_name = []
        if extra:
            record_name.extend(str(item).strip() for item in extra if str(item).strip())
        record_name.extend(
            str(payload.get(key) or "").strip()
            for key in keys
            if str(payload.get(key) or "").strip()
        )

        return " ".join(record_name).strip() or fallback_record_name(payload, "Refugee")

    def construct_intake_record_name(self, payload: dict, extra: list[str] = None) -> str:
        _logger.info("Constructing intake record name for refugee")

        keys = ["first_name", "last_name"]
        record_name = []
        if extra:
            record_name.extend(str(item).strip() for item in extra if str(item).strip())
        record_name.extend(
            str(payload.get(key) or "").strip()
            for key in keys
            if str(payload.get(key) or "").strip()
        )

        return " ".join(record_name).strip()