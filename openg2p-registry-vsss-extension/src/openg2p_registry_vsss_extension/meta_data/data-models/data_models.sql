-- Data models VSSS accepts records under.
--
-- A data model is the entry point of the ingestion pipeline: the partner API
-- resolves one per request, then follows its key paths, semantic patterns and
-- incoming template to turn a payload into a change request.
--
-- The inbound connector surface this extension inherited from the MoWSA NSR
-- lineage has been removed: the edrmc_websub / ud_websub WebSub models pointed
-- at Ethiopian endpoints (websub.hrp.edrmc.gov.et, websub.ud.mowsa.gov.et), and
-- nsr_v11_data_model / nsr_edrmc_data_model carried NSR's Ethiopian payload
-- shape (woreda / zone / kebele). None of it applies to a Uganda VSSS
-- deployment.
--
-- What is left:
--   * two generic file-import paths used by the staff portal's bulk import
--   * VSSS_ODK_V1, the sample ODK pipeline
--
-- `response_template_document_id` must NOT be left NULL on any model a
-- partner or connector posts to. With no response template the partner API
-- returns JSONResponse(content=response.model_dump()), whose
-- response_timestamp is still a datetime, and starlette cannot encode it — so
-- the request fails with HTTP 500 "Unknown Error." even when the record was
-- ingested successfully. templates/vsss_ingest_response.json.j2 carries the
-- full explanation. The two import rows below keep NULL because the staff
-- portal's bulk-import path does not go through that helper.
--
-- VSSS_ODK_V1 is UPPER CASE on purpose. The connector service upper-cases the
-- `data_model` query parameter before calling POST /partner/ingest_data, and
-- g2p_ingest_service resolves it with an exact, case-sensitive comparison on
-- data_model_mnemonic. A mixed-case mnemonic (like the two import rows below,
-- which the staff portal addresses by id) can therefore never be reached from
-- a connector.
INSERT INTO
    "public"."data_models" (
        "data_model_id",
        "data_model_mnemonic",
        "pattern_for_data_model",
        "response_template_document_id",
        "is_active"
    )
VALUES
    (
        '3116dd3a-1f81-46c3-b6a8-88f82fe5aae5',
        'Import file (JSON-L)',
        '*',
        NULL,
        'True'
    ),
    (
        '7a7fefc6-588c-4fb1-a26d-a5414d0ceb38',
        'Import-CSV',
        '*',
        NULL,
        'True'
    ),
    -- Sample ODK pipeline. `pattern_for_data_model` is only consulted when the
    -- caller sends no `data_model` query parameter, so it is a presence test on
    -- the envelope message id rather than anything ODK-specific.
    (
        'vsss_odk_v1_data_model',
        'VSSS_ODK_V1',
        '$.body.header.message_id=>^.+$',
        '2b5d8e43-7c90-4e7a-9d36-4a0f8b6c3e12',
        'True'
    )
ON CONFLICT DO NOTHING;
