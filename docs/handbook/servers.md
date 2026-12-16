# Expose Python Classes

There are two ways to expose your hardware: write the [code first](#code-first), by subclassing `Thing` in Python, or define an [API first](#api-first) that your hardware will adhere to. Both approaches are described below.

## Code First

### Subclass from Thing

Normally, the hardware is interfaced with a computer through Ethernet, USB, an embedded module etc., and one would write a class to encapsulate its properties and commands. Exposing this class to the network or other processes provides access to the hardware for multiple use cases in a client-server model. Such remotely visible Python objects are to be made by subclassing from `Thing`:

```py title="Base Class - Spectrometer Example" linenums="1" hl_lines="10"
from hololinked.core import Thing, Property, action, Event


class OceanOpticsSpectrometer(Thing):
    """
    add class doc here
    """

    def __init__(self, id, serial_number, autoconnect, **kwargs):
        super().__init__(id=id, **kwargs)
        self.serial_number = serial_number
        if autoconnect:
            self.connect()

    def connect(self):
        """
        implement device driver logic/hardware communication protocol here
        to connect to the hardware
        """
        pass
```

`id` is a unique name recognising the instantiated object, allowing multiple instances of the same class to have a remote interface. It is therefore a mandatory argument to be supplied to the `Thing` parent. `id` should be a URI compatible string; non-experts may use strings composed of characters, numbers, forward slashes etc., which look like a part of a browser URL:

```py title="Thing ID" linenums="1" hl_lines="3"
if __name__ == "__main__":
    spectrometer = OceanOpticsSpectrometer(
        id="spectrometer",
        serial_number="S14155",
        autoconnect=True,
        log_level=logging.DEBUG,
    )
    spectrometer.run_with_http_server(port=3569)

```

### Properties

For attributes (like the serial number above), if one requires them to be exposed on the network, one should use "properties" defined in `hololinked.core.properties` to "type define" the attributes of the object (in a Python-idiomatic sense):

```py title="Properties" linenums="1" hl_lines="14"
from hololinked.core import Thing, Property, action, Event
from hololinked.core.properties import Number, Selector, String, List

class OceanOpticsSpectrometer(Thing):
    """
    Spectrometer example object
    """

    serial_number = String(
        default=None, allow_None=True, doc="serial number of the spectrometer"
    )  # type: str, optional native type annotation

    def __init__(self, id, serial_number, autoconnect, **kwargs):
        super().__init__(id=id, serial_number=serial_number, **kwargs)
        # you can also pass properties to init to auto-set (optional)
```

Apart from [predefined attributes](properties/index.md#predefined-typed-properties) like `String`, `Number`, `List` etc., it is possible to create custom properties with [pydantic or JSON schema](properties/index.md#schema-constrained-property). One could also use Python native types with [pydantic](properties/index.md#schema-constrained-property). Only properties defined in `hololinked.core.properties` or a subclass of [`Property`](properties/index.md) (note the capital 'P') can be exposed to the network, not normal Python attributes or Python's own `property`.

### Actions

For methods to be exposed on the network, one can use the `action` decorator:

```py title="Actions" linenums="1" hl_lines="12 15"
from hololinked.core import Thing, Property, action, Event

class OceanOpticsSpectrometer(Thing):
    """
    Spectrometer example object
    """

    def __init__(self, id, serial_number, autoconnect, **kwargs):
        super().__init__(id=id, serial_number=serial_number, **kwargs)
        # you can also pass properties to init to auto-set (optional)
        if autoconnect and self.serial_number is not None:
            self.connect(trigger_mode=0, integration_time=int(1e6))
            # let's say, by default

    @action()
    def connect(self, trigger_mode, integration_time):
        self.device = Spectrometer.from_serial_number(self.serial_number)
        if trigger_mode:
            self.device.trigger_mode(trigger_mode)
        if integration_time:
            self.device.integration_time_micros(integration_time)
```

Properties usually model settings, captured data etc., which have a `read-write` operation (also `read-only` or `read-write-delete` operations) and usually a specific type. Actions are supposed to model activities in the physical world, like executing a control routine, start/stop measurement etc. 

Both properties and actions are symmetric - they can be invoked from within the object and externally by a client and are expected to behave similarly, except when they are constrained by a [state machine](state-machine.md).

Actions can take an arbitrary signature or the arguments can be constrained again using [pydantic or JSON schema](actions.md#payload-validation).

### Serve the Object

To start a server, say an HTTP server, one can call the `run_with_http_server` method after instantiating the `Thing`:

```py title="HTTP Server" linenums="1" hl_lines="8"
if __name__ == "__main__":
    spectrometer = OceanOpticsSpectrometer(
        id="spectrometer",
        serial_number="S14155",
        autoconnect=True,
        log_level=logging.DEBUG,
    )
    spectrometer.run_with_http_server(port=3569)

```

The exposed properties, actions and events (events are discussed [below](#publish-events)) are independent of protocol implementations, therefore, one can start one or multiple protocols to serve the `Thing`:

```py title="Multiple Protocols" linenums="1" hl_lines="5"
if __name__ == "__main__":
    spectrometer = OceanOpticsSpectrometer(
        id="spectrometer", serial_number=None, autoconnect=False
    )
    spectrometer.run(
        access_points=[
            ("HTTP", 3569),
            ("ZMQ", "IPC"),
            ("MQTT", "localhost:1883"),
        ]
    )
```

See the [protocols](protocols/general.md) section for more options to serve the `Thing`.

Generally, all requests to properties and actions are queued. Therefore, only one request is executed at a time as it is assumed that the hardware normally responds to only one (physical-)operation at a time.

This is **only an assumption** to simplify the programming model, given multiple protocols and to avoid unintended race conditions, both logical and in the physical world. One could override them explicitly using [threaded or async methods](actions.md#threaded-async-actions).

It is also expected that the internal state of the Python object is not inadvertently affected by running multiple requests at once to different properties or actions. If a single request or operation takes 5-10ms, one can still run 100s of operations per second. More often than not, the requirement of parallel operations is never the bottleneck in hardware control.

### Overloaded Properties

To overload the get-set of properties to directly apply property values onto devices, one may supply a custom getter & setter method:

```py title="Property Get Set Overload" linenums="1" hl_lines="18-19 23-24"
class Axis(Thing):
    """
    Represents a single axis of stepper module controlling a linear stage
    """

    def execute(self, command):
        # implement device driver logic to send command to hardware
        ...

    referencing_run_frequency = Number(
        bounds=(0, 40000),
        inclusive_bounds=(False, True),
        step=100,
        doc="""Run frequency during initializing (referencing), in Hz (integer value).
            I1AM0x: 40 000 maximum, I4XM01: 4 000 000 maximum""",
    )

    @referencing_run_frequency.getter
    def get_referencing_run_frequency(self):
        resp = self.execute("P08R")
        return int(resp)

    @referencing_run_frequency.setter
    def set_referencing_run_frequency(self, value):
        self.execute("P08S{}".format(value))
```

Properties follow the Python descriptor protocol. In non-expert terms, when a custom get-set method is not provided, properties look like class attributes; however, their data containers are instantiated at object instance level by default. For example, the [`serial_number`](#__codelineno-2-9) property defined previously as `String`, whenever set/written, will be validated as a string and assigned as an attribute to each **instance** of the `Thing` class. This is done with an internally generated name. It is not necessary to know this internally generated name as the property
value can be accessed again in any Python logic using the dot operator, say, <br> [`self.device = Spectrometer.from_serial_number(self.serial_number)`](#__codelineno-3-17) <br>

However, to avoid generating such an internal data container and instead apply the value on the device, one must supply custom get-set methods. This is generally useful as the hardware is a better source of truth about the value of a property. Further, the write value of a property may not always correspond to a read value due to hardware limitations. Say, the write value of `referencing_run_frequency` requested by the user is `1050`, however, the device adjusted it to `1000` automatically. This is dependent on hardware behaviour. 

### Publish Events

Events can asynchronously push data to clients. For example, one can supply clients with the measured data using events:

```py title="Events" linenums="1" hl_lines="19"
from hololinked.core import Thing, Property, action, Event

class OceanOpticsSpectrometer(Thing):
    """
    Spectrometer example object
    """
    measurement_event = Event(
        name="intensity-measurement-event",
        doc="""event generated on measurement of intensity, 
            max 30 per second even if measurement is faster.""",
    )

    def capture(self):
        self._run = True
        while self._run:
            self._intensity = self.device.intensities(
                correct_dark_counts=False, correct_nonlinearity=False
            )
            self.measurement_event.push(self._intensity.tolist())
            self.logger.debug("pushed measurement event")
```

Data may also be polled by the client repeatedly but events save network time or allow sending data which cannot be timed, like alarm messages. Arbitrary payloads are supported, as long as the data is serializable and one can also specify the payload structure using [pydantic or JSON schema](events.md#payload-schema).

Events follow a PUB-SUB model, through any protocol, despite being broker-mediated like MQTT or brokerless like HTTP server sent events/ZMQ pub-sub. They follow a different channel compared to properties and actions and are not blocked by them. The events are emitted very close to execution of `push()`, usually only with microseconds of delay.

To start the `capture` method defined above which will publish the events, one may thread it as follows to send it to the background:

```py title="Events" linenums="1"

class OceanOpticsSpectrometer(Thing):
    """
    Spectrometer example object
    """

    def capture(self):
        self._run = True
        while self._run:
            self._intensity = self.device.intensities(
                correct_dark_counts=False, correct_nonlinearity=False
            )
            self.measurement_event.push(self._intensity.tolist())
            self.logger.debug("pushed measurement event")

    @action()
    def start_acquisition(self):
        if self._acquisition_thread is None:
            # _acquisition_thread defined in __init__
            self._acquisition_thread = threading.Thread(target=self.capture)
            self._acquisition_thread.start()
```

## API First

### Define Thing Model 

In an API-first approach, you first define a "Thing Model", written in either JSON or YAML, which is then bound to an implementation in code. A Thing Model describes the capabilities of a device without any protocol-specific information, since similar hardware capabilities may be exposed over any protocol, and protocols do not define how hardware behaves. It is similar to a class in OOP, except that only the contract and data models are defined.

A Thing Model for a DC power supply could look like the following, in YAML (which must be JSON compatible) or JSON:

=== "YAML"

    ```yaml title="Thing Model" linenums="1"
    "@context": https://www.w3.org/2022/wot/td/v1.1
    "@type": tm:ThingModel
    title: DCPowerSupply
    properties:
        voltage:
            description: Get or set the voltage of the power supply.
            type: number
            unit: V
            minimum: 0
            maximum: 30
            readOnly: false
    actions:
        toggle_power:
            description: Turn the power supply on or off.
            input:
                type: object
                properties:
                    state:
                        type: boolean
                required: [state]
    ```

=== "JSON"

    ```json title="Thing Model" linenums="1"
    {
        "@context": "https://www.w3.org/2022/wot/td/v1.1",
        "@type": "tm:ThingModel",
        "title": "DCPowerSupply",
        "properties": {
            "voltage": {
                "description": "Get or set the voltage of the power supply.",
                "type": "number",
                "unit": "V",
                "minimum": 0,
                "maximum": 30,
                "readOnly": false
            }
        },
        "actions": {
            "toggle_power": {
                "description": "Turn the power supply on or off.",
                "input": {
                    "type": "object",
                    "properties": {
                        "state": {
                            "type": "boolean"
                        }
                    },
                    "required": ["state"]
                }
            }
        }
    }
    ```

As mentioned in the [introduction to this website](../index.md#high-level-overview), the capabilities of a device or a `Thing` can be divided into properties, actions and events. Each interaction in the Thing Model describes its data with JSON Schema terms:

| Interaction | Data fields | Example | W3C reference |
|---|---|---|---|
| Property | JSON Schema terms (`type`, `minimum`, `unit`, …) go directly on the property | `voltage: {type: number, minimum: 0, maximum: 30}` | [PropertyAffordance](https://www.w3.org/TR/wot-thing-description11/#propertyaffordance) |
| Action | `input` (arguments) and `output` (return value), each a JSON schema | `toggle_power: {input: {type: object, properties: {state: {type: boolean}}}}` | [ActionAffordance](https://www.w3.org/TR/wot-thing-description11/#actionaffordance) |
| Event | `data`: the JSON schema of what is pushed to subscribers | `overcurrent: {data: {type: number, unit: A}}` | [EventAffordance](https://www.w3.org/TR/wot-thing-description11/#eventaffordance) |

### Implementation in Code

You still need an implementation in code to bind to the YAML/JSON description. A simple object interface is enough:

```python title="Implementation" linenums="1"
class DCPowerSupply:

    def __init__(self, address: str):
        self.address = address
        # placeholder for connecting to the device at this address

    @property
    def voltage(self) -> float:
        """Get or set the voltage of the power supply."""
        # placeholder for actual device interaction

    @voltage.setter
    def voltage(self, value: float):
        # placeholder for actual device interaction
        ...

    def toggle_power(self, state: bool) -> None:
        """Turn the power supply on or off."""
        # add logic here to turn the power supply on or off
```

Write your properties as attributes of the class and your actions as methods. Use python builtin `property` to define the attributes.

> Events are supported, but their API is not yet mature, so they are not discussed here.

Give your properties, actions and events the same names as in the Thing Model, or specify a name mapping. You do not need to validate property types or action arguments yourself, as this is enforced at runtime.

### Bind Thing Model to Implementation

Expose your `Thing` by binding the model to an instance of your class, and serve it over the protocol of your choice:

```python title="produce" linenums="1"
from hololinked.metadata.wot import ThingModel
from dc_power_supply import DCPowerSupply

thing_model = ThingModel.from_file("dcpowersupply.yaml")  # needs pip install pyyaml
# thing_model = ThingModel.from_file("dcpowersupply.json") # if you have JSON

dc_power_supply = thing_model.produce(impl=DCPowerSupply(address="COM10"), id="dc-power-supply")

dc_power_supply.run_with_http_server()
# OR
# dc_power_supply.run_with_zmq_server()

# OR
# multiple protocols
from hololinked.server import run, HTTPServer, ZMQServer

http_server = HTTPServer()
zmq_server = ZMQServer()
http_server.add(dc_power_supply)
zmq_server.add(dc_power_supply)

run(servers=[http_server, zmq_server])
```

### Override Property and Action Implementations

To use your own definition of a property or action, specify its implementation class when "producing" your `Thing` instance:

```python title="produce" linenums="1"
from hololinked.metadata.wot import ThingModel
from dc_power_supply import DCPowerSupply, KeithleyFunction, KeithleyProperty

thing_model = ThingModel.from_file("dcpowersupply.yaml")  # needs pip install pyyaml
# thing_model = ThingModel.from_file("dcpowersupply.json") # if you have JSON

dc_power_supply = thing_model.produce(
    impl=DCPowerSupply(address="COM10"), 
    id="dc-power-supply", 
    property_impl=KeithleyProperty, 
    action_impl=KeithleyFunction
)
```

Normally, if your properties and actions are available through

- `getattr` and `setattr` for properties
- `getattr` returning bound methods for actions

**you do not have to set `property_impl` or `action_impl`.** This is true for:

- descriptors, which are invoked automatically by Python's attribute lookup
- a custom `__getattr__` or `__setattr__` on your object, through which properties and actions behave as expected with the dot operator
- properties that define `get()`, `set()` and/or `delete()`, and actions that define `__call__()`

In all other cases, you need to supply a `property_impl` or `action_impl`.

> Events are not discussed here, for the same reason as above.