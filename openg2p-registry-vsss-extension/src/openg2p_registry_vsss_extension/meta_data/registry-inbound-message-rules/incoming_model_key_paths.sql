-- Where the partner API finds the envelope fields for a data model.
--
-- One row per data model, and it is NOT optional: g2p_ingest_service raises
-- INVALID_REQUEST ("No incoming_model_key_paths row for data_model_id=...")
-- when a model has none, so a data model without this row rejects every
-- request that reaches it.
--
-- The paths start at `$.body` because the partner API wraps the HTTP request
-- before matching: RequestResponseHelper.construct_http_request builds
-- {"headers": <http headers>, "body": <posted JSON>}. The connector service
-- posts
--
--   {"header": {"message_id", "sender_id", "signature",
--               "signature_algorithm", "timestamp"},
--    "message": {"payload": {<source record>, "register_mnemonic": "..."}}}
--
-- so the envelope lives at $.body.header and the business data at
-- $.body.message.payload.
--
-- key_path_for_sender resolves to the partner mnemonic. It is matched against
-- Partner Management, which is skipped entirely when no PM URL is configured —
-- which is why a local stack needs no partner row for the connector's sender
-- id, while a deployed one does.
INSERT INTO
    "public"."incoming_model_key_paths" (
        "key_path_id",
        "data_model_id",
        "key_path_for_message_id",
        "key_path_for_sender",
        "key_path_for_signature",
        "key_path_for_signature_payload",
        "is_list",
        "key_path_for_list_elements"
    )
VALUES
    (
        'vsss_odk_v1_key_path',
        'vsss_odk_v1_data_model',
        '$.body.header.message_id',
        '$.body.header.sender_id',
        '$.body.header.signature',
        '$.body.message',
        'False',
        '$.body.message'
    )
ON CONFLICT (data_model_id) DO UPDATE SET
    key_path_for_message_id = EXCLUDED.key_path_for_message_id,
    key_path_for_sender = EXCLUDED.key_path_for_sender,
    key_path_for_signature = EXCLUDED.key_path_for_signature,
    key_path_for_signature_payload = EXCLUDED.key_path_for_signature_payload,
    is_list = EXCLUDED.is_list,
    key_path_for_list_elements = EXCLUDED.key_path_for_list_elements;
