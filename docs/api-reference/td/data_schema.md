# DataSchema

::: hololinked.metadata.wot.data_schema.DataSchema
    options:
        show_root_heading: true
        heading_level: 2
        members:
            - title
            - titles
            - description
            - descriptions
            - const
            - default
            - readOnly
            - writeOnly
            - format
            - unit
            - type
            - oneOf

## TD Supported Fields

| field        | supported | meaning                       | default usage                  |
|--------------|-----------|-------------------------------|--------------------------------|
| title        | ✔️ | Provides a human-readable title | label of `Property` or first line of docstring |
| titles       | ➖ | Provides multi-language human-readable titles | to be manually set |
| description  | ✔️ | Provides additional human-readable information | cleaned docstring of `Property` (`doc` value) |
| descriptions | ➖ | Provides multi-language human-readable descriptions | to be manually set |
| const        | ✔️ | `true` when value will remain constant | `Property.constant` value |
| default      | ✔️ | Provides a default value | `Property.default` value |
| format       | ➖ | format pattern such as "date-time", "email", "uri", etc. | to be manually set, will be supported in a future release |
| readOnly     | ✔️ | `true` when value is read-only | `Property.readonly` value |
| writeOnly    | ❌ | `true` when value is write-only | It is assumed that a property always has an associated value that can be read |
| unit         | ✔️ | Provides a human-readable unit | `Property.metadata["unit"]` value |
| type         | ✔️ | Provides a type for the property | typed inferred from specific subclass of `Property`, pydantic models are considered as an `object` currently even when having only one field or a root model (will be fixed in a future release |
| oneOf        | ✔️ | Provides a list of possible values | Usually for properties with `allow_None` apart from its own `type` |

See subclasses for more specific fields under same topic.

::: hololinked.metadata.wot.data_schema.BooleanSchema
    options:
        show_root_heading: true
        heading_level: 2
        members:

::: hololinked.metadata.wot.data_schema.StringSchema
    options:
        show_root_heading: true
        heading_level: 2
        members:
            - pattern
            - minLength
            - maxLength
            - contentEncoding
            - contentMediaType

::: hololinked.metadata.wot.data_schema.NumberSchema
    options:
        show_root_heading: true
        heading_level: 2
        members:
            - minimum
            - maximum
            - exclusiveMinimum
            - exclusiveMaximum
            - multipleOf

::: hololinked.metadata.wot.data_schema.ArraySchema
    options:
        show_root_heading: true
        heading_level: 2
        members:
            - items
            - minItems
            - maxItems

::: hololinked.metadata.wot.data_schema.ObjectSchema
    options:
        show_root_heading: true
        heading_level: 2
        members:
            - properties
            - required
            - additionalProperties

::: hololinked.metadata.wot.data_schema.SelectorSchema
    options:
        show_root_heading: true
        heading_level: 2
        members:
            - properties
            - required
            - items
            - minItems
            - maxItems

::: hololinked.metadata.wot.data_schema.EnumSchema
    options:
        show_root_heading: true
        heading_level: 2
        members:
            - enum
