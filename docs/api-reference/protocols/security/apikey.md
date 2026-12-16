# API Key

::: hololinked.server.security.APIKeySecurity
    options:
        show_root_heading: true
        force_inspection: true
        heading_level: 2
        members:
            - __init__
            - name
            - file
            - record
            - create
            - hash
            - save
            - load
            - validate_input

::: hololinked.server.security.APIKeyRecord
    options:
        show_root_heading: true
        force_inspection: true
        heading_level: 2
        members:
            - name
            - id
            - apikey_hash
            - description
            - created_at
            - expiry_at
            - hasher
