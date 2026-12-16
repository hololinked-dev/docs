# OIDC Direct Access Grant

::: hololinked.client.security.OAuthDirectAccessGrant
    options:
        show_root_heading: true
        heading_level: 2
        members:
            - __init__
            - token_endpoint
            - client_id
            - client_secret
            - revocation_endpoint
            - username
            - password
            - scope
            - grant_type

::: hololinked.client.security.OAuth2Security
    options:
        show_root_heading: true
        heading_level: 2
        members:
            - __init__
            - http_header_name
            - http_header
            - login
            - logout
            - refresh_tokens

::: hololinked.client.security.ROPC
    options:
        show_root_heading: true
        heading_level: 2
        members:
            - access_token
            - scope
            - refresh_token
            - expires_in
            - token_type
            - id_token
