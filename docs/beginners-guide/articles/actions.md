# Actions

[API Reference](../../api-reference/action/index.md)

Only methods decorated with `action()` are exposed to clients.

```py title="Actions" linenums="1" hl_lines="5 10 15 16 21 25"
class GentecOpticalEnergyMeter(Thing):
    """
    Gentec EO optical energy meters with serial interface
    """
    @action()
    def set_current_value_as_zero_offset(self):
        """Set current value as offset for further measurements"""
        self.serial_comm_handle.execute_instruction("*SOU")

    @action()
    def clear_zero_offset(self):
        """Clear any offset for measurements, i.e. set offset to 0"""
        self.serial_comm_handle.execute_instruction("*COU")

    @action()
    @classmethod
    def ping(cls):
        """class method example as action - ping server"""
        return datetime.datetime.now().strftime("%H:%M:%S")

    # not an action, just a plain method
    def loop(self):
        """runs the measurement/monitoring loop"""

    # not an action, just a plain class method
    @classmethod
    def format_number_as_instruction_string(cls, value: str) -> str:
        """
```

## Payload Validation

If arguments are loosely typed, the action will be invoked with the given payload without any validation. One may validate them manually inside the method. However, one can also specify the expected argument schema using either `JSON Schema` or `pydantic` models:

<a id="actions-argument-schema"></a>
=== "JSON Schema"

    === "Single Argument"

        Specify the expected type of the argument (with or without a name):

        ```py title="Input Schema" linenums="1" hl_lines="8"
        class GentecOpticalEnergyMeter(Thing):
            """
            Gentec EO optical energy meters with serial interface
            """

            # action with input schema
            @action(
                input_schema={
                    "type": "string",
                    "enum": ["QE25LP-S-MB", "QE12LP-S-MB-QED-D0"],
                }
            )
            def set_sensor_model(self, value: str):
                """
                Set the attached sensor to the meter under control.
                Sensor should be defined as a class and added to the AllowedSensors dict.
                """
                sensor = allowed_sensors[value](id="sensor")
                sensor.configure_meter(self)
                self._attached_sensor = sensor
        ```

        ???+ note "JSON schema seen in Thing Description"

            ```py
            GentecOpticalEnergyMeter.set_sensor_model.to_affordance().json()
            ```

            ```json
            {
                "description": "Set the attached sensor to the meter under control. Sensor should be defined as a class and added to the AllowedSensors dict.",
                "input": {
                    "type": "string",
                    "enum": ["QE25LP-S-MB", "QE12LP-S-MB-QED-D0"]
                },
                "synchronous": True
            }
            ```

    === "Multiple Arguments"

        Specify the argument names under the `properties` field with `type` as `object`.
        Names not found in the `properties` field can be subsumed under the Python unpacking operator `**kwargs` if necessary (don't set `additionalProperties` to `False` in that case).

        ```py title="Input Schema with Multiple Arguments" linenums="1" hl_lines="32"
        set_channel_schema = {
            "type": "object",
            "properties": {
                "channel": {"type": "string", "enum": ["A", "B", "C", "D"]},
                "enabled": {"type": "boolean"},
                "voltage_range": {
                    "type": "string",
                    "enum": [
                        "10mV",
                        "20mV",
                        "50mV",
                        "100mV",
                        "200mV",
                        "500mV",
                        "1V",
                        "2V",
                        "5V",
                        "10V",
                        "20V",
                        "50V",
                        "MAX_RANGES",
                    ],
                },
                "offset": {"type": "number"},
                "coupling": {"type": "string", "enum": ["AC", "DC"]},
                "bw_limiter": {"type": "string", "enum": ["full", "20MHz"]},
            },
        }

        class Picoscope6000(Picoscope):

            @action(input_schema=set_channel_schema)
            def set_channel(
                self,
                channel: str,
                enabled: bool = True,
                v_range: str = "2V",
                offset: float = 0,
                coupling: str = "DC_1M",
                bw_limiter: str = "full",
            ) -> None:
                """
                Set the parameter for a channel.
                https://www.picotech.com/download/manuals/picoscope-6000-series-a-api-programmers-guide.pdf
                """
        ```

        ???+ note "JSON schema seen in Thing Description"

            ```py
            Picoscope6000.set_channel.to_affordance().json()
            ```

            ```json
            {
                "description": "Set the parameter for a channel. https://www.picotech.com/download/manuals/picoscope-6000-series-a-api-programmers-guide.pdf",
                "input": {
                    "type": "object",
                    "properties": {
                        "channel": {"type": "string", "enum": ["A", "B", "C", "D"]},
                        "enabled": {"type": "boolean"},
                        "voltage_range": {
                            "type": "string",
                            "enum": [
                                "10mV",
                                "20mV",
                                "50mV",
                                "100mV",
                                "200mV",
                                "500mV",
                                "1V",
                                "2V",
                                "5V",
                                "10V",
                                "20V",
                                "50V",
                                "MAX_RANGES"
                            ]},
                        "offset": {"type": "number"},
                        "coupling": {"type": "string", "enum": ["AC", "DC"]},
                        "bw_limiter": {"type": "string", "enum": ["full", "20MHz"]}
                    }
                },
                "synchronous": True
            }
            ```

    === "Return Type"

        Specify the return type under the `output_schema` field:

        ```py title="With Return Type" linenums="1" hl_lines="38 39"
        analog_offset_input_schema = {
            "type": "object",
            "properties": {
                "voltage_range": {
                    "type": "string",
                    "enum": [
                        "10mV",
                        "20mV",
                        "50mV",
                        "100mV",
                        "200mV",
                        "500mV",
                        "1V",
                        "2V",
                        "5V",
                        "10V",
                        "20V",
                        "50V",
                        "MAX_RANGES",
                    ],
                },
                "coupling": {"type": "string", "enum": ["AC", "DC"]},
            },
        }

        analog_offset_output_schema = {
            "type": "array",
            "minItems": 2,
            "maxItems": 2,
            "items": {
                "type": "number",
            },
        }

        class Picoscope6000(Picoscope):

            @action(
                input_schema=analog_offset_input_schema,
                output_schema=analog_offset_output_schema,
            )
            def get_analogue_offset(
                self, voltage_range: str, coupling: str
            ) -> typing.Tuple[float, float]:
        ```

        ???+ note "JSON schema seen in Thing Description"

            ```py
            Picoscope6000.get_analogue_offset.to_affordance().json()
            ```

            ```json
            {
                "description": "analogue offset for a voltage range and coupling",
                "synchronous": True,
                "input": {
                    "type": "object",
                    "properties": {
                        "voltage_range": {
                            "type": "string",
                            "enum": ["10mV",
                                "20mV",
                                "50mV",
                                "100mV",
                                "200mV",
                                "500mV",
                                "1V",
                                "2V",
                                "5V",
                                "10V",
                                "20V",
                                "50V",
                                "MAX_RANGES"
                            ]
                        },
                        "coupling": {"type": "string", "enum": ["AC", "DC"]}
                    }
                },
                "output": {
                    "type": "array",
                    "minItems": 2,
                    "maxItems": 2,
                    "items": {"type": "number"}
                },
            }
            ```

=== "pydantic"

    === "Single Argument"

        Type annotate the argument, either plainly or with `Annotated`. A pydantic model will be composed with the argument name as the field name and the type annotation as the field type:

        ```py title="Input Schema with Single Argument" linenums="1" hl_lines="7"
        from typing import Annotated

        class GentecOpticalEnergyMeter(Thing):

            @action()
            def start_acquisition(self,
                max_count: Annotated[int, Field(gt=0)]
            ) -> None:
                """
                Start acquisition of energy measurements.

                Parameters
                ----------
                max_count: int
                    maximum number of measurements to acquire before stopping automatically.
                """
        ```

        ???+ note "JSON schema seen in Thing Description"

            ```py
            GentecOpticalEnergyMeter.start_acquisition.to_affordance().json()
            ```

            ```json
            {
                "description": "Start acquisition of energy measurements. max_count: maximum number of measurements to acquire before stopping automatically.",
                "input": {
                    "properties": {
                        "max_count": {
                            "exclusiveMinimum": 0,
                            "type": "integer"
                        }
                    },
                    "required": ["max_count"],
                    "title": "start_acquisition_input",
                    "type": "object"
                },
                "synchronous": True
            }
            ```

    === "Multiple Arguments"

        Again, type annotate the arguments, either plainly or with `Annotated`:

        ```py title="Input Schema with Multiple Arguments"
        from typing import Literal

        class Picoscope6000(Thing):

            @action()
            def set_channel(
                self,
                channel: Literal["A", "B", "C", "D"],
                enabled: bool = True,
                v_range: Literal[
                    "10mV",
                    "20mV",
                    "50mV",
                    "100mV",
                    "200mV",
                    "500mV",
                    "1V",
                    "2V",
                    "5V",
                    "10V",
                    "20V",
                    "50V",
                    "MAX_RANGES",
                ] = "2V",
                offset: float = 0,
                coupling: Literal["AC", "DC"] = "DC_1M",
                bw_limiter: Literal["full", "20MHz"] = "full",
            ) -> None:
        ```

        ???+ note "JSON schema seen in Thing Description"

            ```py
            Picoscope6000.set_channel.to_affordance().json()
            ```

            ```json
            {
                "description": "Set the parameter for a channel. https://www.picotech.com/download/manuals/picoscope-6000-series-a-api-programmers-guide.pdf",
                "input": {
                    "properties": {
                        "channel": {
                            "enum": ["A", "B", "C", "D"],
                            "type": "string"
                        },
                        "enabled": {"default": True, "type": "boolean"},
                        "v_range": {
                            "default": "2V",
                            "enum": [
                                "10mV",
                                "20mV",
                                "50mV",
                                "100mV",
                                "200mV",
                                "500mV",
                                "1V",
                                "2V",
                                "5V",
                                "10V",
                                "20V",
                                "50V",
                                "MAX_RANGES"
                            ],

                            "type": "string"
                        },
                        "offset": {"default": 0, "type": "number"},
                        "coupling": {
                            "default": "DC_1M",
                            "enum": ["AC", "DC"],
                            "type": "string"
                        },
                        "bw_limiter": {
                            "default": "full",
                            "enum": ["full", "20MHz"],
                            "type": "string"
                        }
                    },
                    "required": ["channel"],
                    "type": "object"
                },
                "synchronous": True
            }
            ```

    === "Return Type"

        Type annotate the return type:

        ```py
        from typing import Annotated
        from pydantic import Field

        class SerialUtility(Thing):

            @action()
            def execute_instruction(
                self, command: str, return_data_size: Annotated[int, Field(ge=0)] = 0
            ) -> str:
                """
                executes instruction given by the ASCII string parameter 'command'. If return data size is greater than 0, it reads the response and returns the response. Return Data Size - in bytes - 1 ASCII character = 1 Byte.
                """
        ```

        ???+ note "JSON schema seen in Thing Description"

            ```py
            SerialUtility.execute_instruction.to_affordance().json()
            ```

            ```json
            {
                "description": "executes instruction given by the ASCII string parameter 'command'. If return data size is greater than 0, it reads the response and returns the response. Return Data Size - in bytes - 1 ASCII character = 1 Byte.",
                "input": {
                    "properties": {
                        "command": {"type": "string"},
                        "return_data_size": {"default": 0, "minimum": 0, "type": "integer"}
                    },
                    "required": ["command"],
                    "type": "object"
                },
                "output": {"type": "string"},
                "synchronous": True
            }
            ```

    === "Supply Models Directly"

        If the composed models from the type annotations are not sufficient or contain errors, one may directly supply the models:

        ```py title="With Direct Models" linenums="1" hl_lines="3 7 22"
        from pydantic import BaseModel, field_validator

        class CommandModel(BaseModel):
            command: str
            return_data_size: int = Field(0, ge=0)

            @field_validator("command")
            def validate_command(cls, v):
                if not isinstance(v, str) or not v:
                    raise ValueError("Command must be a non-empty string")
                if command not in SerialUtility.supported_commands:
                    raise ValueError(f"Command {command} is not supported")
                return v

        class ResponseModel(BaseModel):
            response: str = Field(..., description="Response from the device")

        class SerialUtility(Thing):

            supported_commands = ["*IDN?", "MEAS:VOLT?", "MEAS:CURR?"]

            @action(input_schema=CommandModel, output_schema=ResponseModel)
            def execute_instruction(self, command: str, return_data_size: int = 0) -> str:
                """
                executes instruction given by the ASCII string parameter 'command'
                """
        ```

<!-- To enable this, set global attribute`allow_relaxed_schema_actions=True`. This setting is used especially when a schema is useful for validation of arguments but not available - not for methods with no arguments.

```py title="Relaxed or Unavailable Schema for Actions" linenums="1"
    timestamp: str
    energy: float

    def json(self):
        return {"timestamp": self.timestamp, "energy": self.energy}
        allow_None=False,
        doc="maximum length of data string to be sent to the device",
``` -->

It is always possible to perform custom validation of the arguments after invoking the action:

```py title="Custom Validation" linenums="1"
from hololinked.param import ParameterizedFunction
class OceanOpticsSpectrometer(Thing):
    """
    Test object for testing the server
    """

    def __init__(self, instance_name, **kwargs):
        super().__init__(instance_name=instance_name, **kwargs)
        self.last_intensity = numpy.array([0 for i in range(1024)])

    last_intensity = ClassSelector(
        default=None,
        allow_None=True,
        class_=numpy.ndarray,
        doc="last measurement intensity (in arbitrary units)",
    )

    @action()
    def subtract_custom_background(self, custom_background):
        if not isinstance(custom_background, numpy.ndarray):
```

<!-- The last and least preferred possibility is to use `ParameterizedFunction`:

```py title="Parameterized Function" linenums="1"


if __name__ == "__main__":
    multiprocessing.Process(target=server).start()
    client()


class OceanOpticsSpectrometer(Thing):
    """
    Test object for testing the server
    """

    def __init__(self, instance_name, **kwargs):
        super().__init__(instance_name=instance_name, **kwargs)
        self.last_intensity = numpy.array([0 for i in range(1024)])

    last_intensity = ClassSelector(
        default=None,
        allow_None=True,
        class_=numpy.ndarray,
        doc="last measurement intensity (in arbitrary units)",
    )

    @action()
    class subtract_custom_background(ParameterizedFunction):
        """Test function with return value"""

        custom_background = ClassSelector(
            default=None,
            allow_None=True,
            class_=numpy.ndarray,
            doc="""background intensity to subtract 
                                    from the last measurement intensity
                                    (in arbitrary units)""",
        )

        def __call__(
            self,
            instance: "OceanOpticsSpectrometer",
            custom_background: numpy.ndarray,
        ) -> numpy.ndarray:
            return instance.last_intensity - custom_background
```

`ParameterizedFunction`(s) are classes that implement the `__call__` method and whose arguments are type defined using the same objects as properties. However, this type definition using a `Property` object does not make these properties of the `Thing`. The implementation follows the convention used by `param` where the
properties are termed as "parameters" (also hence the word "ParameterizedFunction").

The `__call__` method signature accepts its own self as the first argument,
followed by the `Thing` instance as the second argument and then the arguments supplied by the client. On the
client side, there is no difference between invoking a normal action and an action implemented as
`ParameterizedFunction`:

=== "server"

    ```py title="Custom Validation" linenums="1"
                [1 for i in range(len(client.last_intensity))]
            )
        )
        print("reply", type(ret), ret)
        # prints - reply <class 'numpy.ndarray'> [-1 -1 -1 ... -1 -1 -1]


    ```

=== "client"

    ```py title="Custom Validation" linenums="1"


    def client():
        client = ObjectProxy(
            instance_name="spectrometer", protocol="IPC", serializer="pickle"
        )
        ret = client.subtract_custom_background(
    ``` -->

## Threaded & Async Actions

Actions can be made asynchronous or threaded by setting the `synchronous` flag to `False`. For methods that are **not** `async`,
they will run in a separate thread:

```py title="Threaded Actions" linenums="3"
class ServoMotor(Thing):

    @action(synchronous=False)
    def poll_device_state(self) -> str:
        """check device state, especially when it got stuck up"""
        ...

    @action(threaded=True) # exactly the same effect for sync methods
    def poll_device_state(self) -> str:
        """check device state, especially when it got stuck up"""
        ...
```

The return value is fetched and returned to the client. One could also start long running actions without fetching a return value
(although it would be better in many cases to manually thread out a long running action):

```py title="Threaded Actions" linenums="3"
class DCPowerSupply(Thing):
    """A DC Power Supply from 0-30V"""

    # The suitability of this example in a realistic use case is untested
    @action(threaded=True)
    def monitor_over_voltage(self, period: float = 5):
        """background voltage monitor loop"""
        while True:
            voltage = self.measure_voltage()
            if voltage > self.over_voltage_threshold:
                timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
                self.over_voltage_event(
                    dict(
                        timestamp=timestamp,
                        voltage=voltage
                    )
                )
            time.sleep(period)
```

For `async` actions, they are scheduled in the running event loop as a task:

```py title="Async Actions" linenums="3"
class DCPowerSupply(Thing):

    @action(synchronous=False)
    # @action(create_task=True) # exactly the same effect for async methods
    async def monitor_over_voltage(self, period: float = 5):
        """background monitor loop"""
        while True:
            voltage = await asyncio.get_running_loop().run_in_executor(
                            None, self.measure_voltage
                    )
            if voltage > self.over_voltage_threshold:
                timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
                self.over_voltage_event(
                    dict(
                        timestamp=timestamp,
                        voltage=voltage
                    )
                )
            await asyncio.sleep(period)
    # The suitability of this example in a realistic use case is untested
```

For long running actions that do not return, call them with the `oneway` flag on the client, otherwise expect a `TimeoutError`:

```py
client.invoke_action("monitor_over_voltage", period=10, oneway=True)
```

## Thing Description Metadata

| field       | supported | description                                                                                                                     |
| ----------- | --------- | ------------------------------------------------------------------------------------------------------------------------------- |
| input       | ✓         | schema of the input payload (validation carried out)                                                                            |
| output      | ✓         | schema of the output payload (validation not carried out)                                                                       |
| safe        | ✓         | whether the action is safe to execute, only treated as metadata                                                               |
| idempotent  | ✓         | whether the action is idempotent, `True` when the action is executable in all states of a state machine, otherwise `False`      |
| synchronous | ✓         | whether the action is synchronous, `False` for threaded actions and async actions which are scheduled in the running event loop |
