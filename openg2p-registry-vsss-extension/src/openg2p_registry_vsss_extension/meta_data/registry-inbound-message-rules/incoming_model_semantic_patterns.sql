-- Which register and intake form a payload belongs to, and where its business
-- data sits inside the envelope.
--
-- The partner API evaluates every semantic pattern for the resolved data model
-- and keeps the ones whose `pattern_for_register` matches. The pattern syntax
-- is `<jsonpath>=>'<regex>'` without the quotes: a JSONPath, the literal `=>`,
-- then a regular expression the value at that path must match. NULL means
-- "always matches".
--
-- Both rows below key off `registration_type`, which the ODK form carries and
-- the connector passes through untouched. That lets one form feed both
-- registers: the connector also reads the same field and overrides its own
-- register mnemonic from it (see IngestionService._resolve_route_targets), so
-- the two sides agree without extra configuration.
--
-- `raw_payload_enricher_class` is NOT NULL. It names a class in the
-- extension's ingestion_pipeline.enricher_services, resolved at runtime via
-- the `openg2p_registry_extensions` alias the platform entrypoints install
-- from REGISTRY_EXTENSION_MODULE. The Spdci create enrichers are pass-throughs
-- — use one unless the payload genuinely needs server-side enrichment.
INSERT INTO
    "public"."incoming_model_semantic_patterns" (
        "semantic_pattern_id",
        "data_model_id",
        "register_id",
        "pattern_for_register",
        "key_path_for_business_payload",
        "raw_payload_enricher_class",
        "intake_form_id",
        "pattern_for_intake_form"
    )
VALUES
    -- Individual register (a1a4d25a…) + Individual Intake Form (dcf019af…)
    (
        'vsss_odk_v1_individual_pattern',
        'vsss_odk_v1_data_model',
        'a1a4d25a-1cd4-4356-abac-985a0b3c6bcd',
        '$.body.message.payload.registration_type=>^individual$',
        '$.body.message.payload',
        'G2PSpdciIndividualCreateEnricherService',
        'dcf019af-458c-43be-9343-16dfc38a2475',
        '$.body.message.payload.registration_type=>^individual$'
    ),
    -- Household register (9055ab43…) + Household Intake Form (7a7cbf4b…)
    (
        'vsss_odk_v1_household_pattern',
        'vsss_odk_v1_data_model',
        '9055ab43-c85d-4833-bd00-ca657bb72644',
        '$.body.message.payload.registration_type=>^household$',
        '$.body.message.payload',
        'G2PSpdciHouseholdCreateEnricherService',
        '7a7cbf4b-2b9f-49df-a50e-f10b1b7e6b6d',
        '$.body.message.payload.registration_type=>^household$'
    )
ON CONFLICT (semantic_pattern_id) DO UPDATE SET
    register_id = EXCLUDED.register_id,
    pattern_for_register = EXCLUDED.pattern_for_register,
    key_path_for_business_payload = EXCLUDED.key_path_for_business_payload,
    raw_payload_enricher_class = EXCLUDED.raw_payload_enricher_class,
    intake_form_id = EXCLUDED.intake_form_id,
    pattern_for_intake_form = EXCLUDED.pattern_for_intake_form;
