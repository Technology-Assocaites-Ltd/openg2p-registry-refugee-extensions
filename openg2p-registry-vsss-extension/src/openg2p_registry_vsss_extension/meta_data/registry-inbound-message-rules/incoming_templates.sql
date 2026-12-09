-- Transformation template bound to the generic JSON-L import path.
--
-- The nsr_edrmc_* and nsr_v11_* template bindings that used to sit here were
-- removed with the rest of the NSR-inherited inbound surface.
INSERT INTO
    "public"."incoming_templates" (
        "template_id",
        "register_id",
        "data_model_id",
        "template_document_id",
        "jsonld_expansion_required",
        "created_at",
        "updated_at"
    )
VALUES
    (
        'd8f9a188-fec4-4465-b4f0-59565ff3f092',
        '9055ab43-c85d-4833-bd00-ca657bb72644',
        '3116dd3a-1f81-46c3-b6a8-88f82fe5aae5',
        'd2e7bd22-edd2-446b-82f3-6a6044c7c732',
        'False',
        '2026-05-13 05:50:00.260793',
        NULL
    ),
    -- Sample ODK pipeline. The lookup is (data_model_id, register_id) and it
    -- uses scalar_one_or_none, so there must be exactly one row per pair; both
    -- registers the semantic patterns can select therefore need their own row,
    -- or the transformation stage fails with "Template not found".
    --
    -- jsonld_expansion_required is False: an ODK submission is plain JSON with
    -- no @context, and pyld's expand() would reduce it to an empty list.
    (
        'c4e1b8a7-3d26-4f95-8a07-6b2f9d4e1a53',
        'a1a4d25a-1cd4-4356-abac-985a0b3c6bcd',
        'vsss_odk_v1_data_model',
        '0f3b6c21-5a7e-4c58-9b14-2e8d6f4a1c90',
        'False',
        '2026-04-01 00:00:00',
        NULL
    ),
    (
        'd5f2c9b8-4e37-4a06-9b18-7c3e0a5f2b64',
        '9055ab43-c85d-4833-bd00-ca657bb72644',
        'vsss_odk_v1_data_model',
        '1a4c7d32-6b8f-4d69-8c25-3f9e7a5b2d01',
        'False',
        '2026-04-01 00:00:00',
        NULL
    )
ON CONFLICT DO NOTHING;
