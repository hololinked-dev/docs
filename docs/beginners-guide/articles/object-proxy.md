# Object Proxy

[API Reference](../../api-reference/clients/object-proxy.md)

`ObjectProxy` is a procedural client meant to consume a `Thing` instance where the interactions with a property, action or event can be abstracted as operations like:

- Read/Write/Observe Property
- Invoke Action
- Subscribe/Unsubscribe Event

One would require a [Thing Description](https://www.w3.org/TR/wot-thing-description11/#introduction-td) to construct the client. The `ThingDescription` contains the metadata of the `Thing` like available properties, actions and events, their data types, their protocols and endpoints (called `forms`), among other metadata, in JSON format. 

!!! Info

    See some online hosted examples at the [examples website](https://examples.hololinked.dev) - 
    [Camera](https://examples.hololinked.dev/simulations/camera/resources/wot-td?ignore_errors=true) | 
    [Spectrometer](https://examples.hololinked.dev/simulations/spectrometer/resources/wot-td) | 
    [Oscilloscope](https://examples.hololinked.dev/simulations/oscilloscope/resources/wot-td) <br/>

The purpose of this JSON metadata is to provide both a human and machine readable description of the `Thing` and its capabilities, so that clients can automatically discover and interact with it without prior knowledge. In `hololinked`, this JSON document is automatically generated and served by the server protocols. There is less need to manually create said `ThingDescription`, unless one wants to highly customize it.

To instantiate an `ObjectProxy`, use the `ClientFactory` for one protocol at a time:

!!! Note

    Only one protocol is allowed per `ObjectProxy` client. You can always create multiple clients if you need multiple protocols. 

=== "HTTP"

    ```py title="HTTP Client" linenums="1"
    from hololinked.client import ClientFactory

    thing = ClientFactory.http(url="http://localhost:8000/my-thing/resources/wot-td")
    ```
    For HTTP, one needs to append `/resources/wot-td` to the URL to load an automatically generated `Thing Description` 
    from the HTTP server serving the `Thing`.

=== "ZMQ"

    For `TCP`:

    ```py title="ZMQ Client TCP" linenums="1"
    from hololinked.client import ClientFactory

    thing = ClientFactory.zmq(
        server_id="test-server",
        thing_id="my-thing",
        access_point="tcp://localhost:5555"
    )
    ```

    For `IPC`:

    ```py title="ZMQ Client IPC" linenums="1"
    thing = ClientFactory.zmq(
        server_id="test-server",
        thing_id="my-thing",
        access_point="IPC"
    )
    ```

    For ZMQ, one needs to specify the `server_id`, `thing_id` and the `access_point` (say, `TCP` or `IPC`) where the server is accessible. These values are customizable while instantiating an instance of the [`ZMQServer`](../articles/protocols/general.md). If the `run()` method on the `Thing` instance was used, the `server_id` defaults to `thing_id`.    
 
    When using ZMQ-TCP, on the server side one may specify the address as `access_point="tcp://*:5555"` to bind on all interfaces. On the client side, however, one must use the explicit address containing the machine hostname, like `access_point="tcp://my-raspberry-pi:5555"` or `access_point="tcp://localhost:5555"`.

    The `Thing Description` is fetched automatically from the server while mediating the connection.

=== "MQTT"

    ```py title="MQTT Consumer" linenums="1"
    from hololinked.client import ClientFactory

    thing = ClientFactory.mqtt(
        hostname="mqtt://my-mqtt-broker.com",
        thing_id="my-thing",
        username=os.getenv("USERNAME"),
        password=os.getenv("PASSWORD")
    )
    ```

    The `Thing Description` is published to the MQTT Broker under the topic `<thing_id>/thing-description` by the server, 
    and the `ClientFactory` subscribes to the `Thing Description` and constructs the `ObjectProxy`.

    MQTT currently supports only events and properties that publish change events.

### read and write properties

To read and write properties by name, one can use `read_property` and `write_property`, or the dot operator:

```py title="read and write property" linenums="1"
# create client
spectrometer = ClientFactory.http(
    url="http://localhost:8000/spectrometer/resources/wot-td"
)
# setting property by name
spectrometer.write_property("serial_number", "USB2+H15897")
# setting property with dot operator leads to the same effect
spectrometer.serial_number = "USB2+H15897"

# similar API for reading property
print(spectrometer.serial_number)  # prints 'USB2+H15897'
print(spectrometer.read_property("serial_number"))  # prints 'USB2+H15897'
```

To read and write multiple properties:

```py title="read and write multiple properties" linenums="1"
# read and write multiple properties
print(
    spectrometer.read_multiple_properties(
        names=["integration_time", "trigger_mode"]
    )
)
spectrometer.write_multiple_properties(
    integration_time=100, nonlinearity_correction=False
)  # pass properties as keyword arguments
print(
    spectrometer.read_multiple_properties(
        names=[
            "state",
            "nonlinearity_correction",
            "integration_time",
            "trigger_mode",
        ]
    )
)
```

### invoke actions

One can also access actions with the dot operator and supply positional and keyword arguments:

```py title="invoke actions with dot operator" linenums="1"
# normal action call
# with keyword arguments
spectrometer.connect(trigger_mode=2, integration_time=1000)
spectrometer.disconnect()
# with positional arguments
spectrometer.connect(2, 1000)
spectrometer.disconnect()
# with both positional and keyword arguments
spectrometer.connect(2, integration_time=1000)
spectrometer.disconnect()
```

One can also use `invoke_action` to invoke an action by name:

```py title="invoke_action()" linenums="1"
# using invoke_action
spectrometer.connect()
spectrometer.invoke_action("disconnect")
# keyword arguments
spectrometer.invoke_action("connect", trigger_mode=2, integration_time=1000)
spectrometer.invoke_action("disconnect")
# positional arguments
spectrometer.invoke_action("connect", 2, 1000)
spectrometer.invoke_action("disconnect")
# with both positional and keyword arguments
spectrometer.invoke_action("connect", 2, integration_time=1000)
spectrometer.invoke_action("disconnect")
```

### oneway scheduling

`oneway` scheduling does not fetch return values or exceptions that might occur while executing a property or an action. The server schedules the operation and returns an empty response to the client, allowing it to process further logic. It is possible to set a property, set multiple or all properties or invoke an action in oneway. Other operations are not supported.

```py title="oneway=True" linenums="1"
# oneway action call
spectrometer.invoke_action(
    "connect", trigger_mode=2, integration_time=1000, oneway=True
)
spectrometer.invoke_action("disconnect", oneway=True)
# oneway action with positional arguments
spectrometer.invoke_action("connect", 2, 1000, oneway=True)
# write multiple properties one way
spectrometer.write_multiple_properties(
    integration_time=100, nonlinearity_correction=False, oneway=True
)
# read multiple properties one way not supported
# as return value is mandatory
print(
    spectrometer.read_multiple_properties(
        names=[
            "state",
            "nonlinearity_correction",
            "integration_time",
            "trigger_mode",
        ]
    )
)
# write property one way
spectrometer.write_property("integration_time", 100, oneway=True)
```

Simply provide the keyword argument `oneway=True` to the operation method.

`oneway` must always be specified as a keyword argument. Due to this reason, one cannot have an action argument or a property on the server named `oneway` as it is a reserved keyword argument to such methods on the client. At least they become inaccessible on the `ObjectProxy`.

### no-block scheduling

`noblock` allows scheduling a property or action and collecting the reply later:

```py title="noblock=True" linenums="1"
# no block calls
spectrometer1_proxy = ClientFactory.zmq(
    server_id="server1",
    thing_id="spectrometer1",
    access_point="tcp://mypc1:8000",
)
spectrometer2_proxy = ClientFactory.http(
    url="http://mypc2:8000/spectrometer2/resources/wot-td"
)

reply_ids = []

for client in [spectrometer1_proxy, spectrometer2_proxy]:
    reply_id = client.write_property(
        "background_correction", "AUTO", noblock=True
    )
    reply_ids.append(reply_id)

# no return value expected, exceptions will be raised on read_reply and will not be None
assert all(client.read_reply(reply_id) is None for reply_id in reply_ids)
reply_ids = []

for client in [spectrometer1_proxy, spectrometer2_proxy]:
    reply_id = client.invoke_action(
        "start_acquisition",
        trigger_mode=2,
        integration_time=1000,
        noblock=True,
    )
    reply_ids.append(reply_id)

# no return value expected, exceptions will be raised on read_reply and will not be None
assert all(client.read_reply(reply_id) is None for reply_id in reply_ids)
```

When using `read_reply()`, `noblock` calls raise an exception on the client if the server raised its own exception or fetch the return value.

<!-- We supported this before, but not now, TODO re-enable -->
<!-- Timeout exceptions are raised when there is no reply within timeout specified.

```py title="Timeout on read_reply" linenums="1"
reply_id3 = spectrometer1_proxy.invoke_action("disconnect")
reply_id4 = spectrometer2_proxy.invoke_action("disconnect")
# say disconnecting take 1 second per spectrometer
spectrometer1_proxy.read_reply(reply_id3, timeout=0.05)  # 50 milliseconds
# can raise TimeoutError
```
-->

!!! Note

    One cannot combine `oneway` and `noblock` - `oneway` takes precedence over `noblock`.

### async client-side scheduling

All operations on the `ObjectProxy` can also be invoked in an asynchronous manner within an `async` function.
Simply prefix `async_` to the method name, like `async_read_property`, `async_write_property`, `async_invoke_action` etc.:

```py title="asyncio" linenums="1"
import asyncio

spectrometer1 = ObjectProxy.zmq(
    server_id="spectrometer", thing_id="spectrometer1", access_point="IPC"
)
spectrometer2 = ObjectProxy.http(
    url="http://localhost:8000/spectrometer2/resources/wot-td"
)


async def setup_spectrometer(spectrometer: ObjectProxy, serial_number: str):
    # write a property
    await spectrometer.async_write_property("serial_number", serial_number)
    # invoke action
    await spectrometer.async_invoke_action(
        "connect", trigger_mode=2, integration_time=1000
    )
    # write multiple properties
    await spectrometer.async_write_multiple_properties(
        background_correction="AUTO", nonlinearity_correction=False
    )
    await spectrometer.async_invoke_action("start_acquisition")


asyncio.run(
    asyncio.gather(
        setup_spectrometer(spectrometer1, "USB2+H15897"),
        setup_spectrometer(spectrometer2, "USB2+H15898"),
    )
)
```

There is no support for dot operator based access for asyncio. One may also note that `async` operations
do not change the nature of the execution on the server side.
`asyncio` on `ObjectProxy` is purely a client-side non-blocking network call, so that one can
simultaneously perform other async operations while the client is waiting for said network operation to complete.

!!! Note

    `oneway` and `noblock` are not supported for async calls due to the asynchronous nature of the
    operations themselves.

### subscribe and unsubscribe events

To subscribe to an event, use the `subscribe_event` method and pass a callback function that accepts a single argument, the event data:

```py title="subscribe_event()" linenums="1"
from hololinked.client.abstractions import SSE

def update_plot(event: SSE):
    plt.clf()  # Clear the current figure
    plt.plot(x_axis, event.data["spectrum"], color='red', linewidth=2)
    plt.title(f'Live Spectrum - {event.data["timestamp"]} UTC')
    # assuming event data is a dictionary with keys spectrum and timestamp

spectrometer.subscribe_event("intensity_measurement_event", callbacks=update_plot)
```

It is possible to also use bound methods as callbacks. To unsubscribe from an event, use the `unsubscribe_event` method:

```py title="unsubscribe_event()" linenums="1"
spectrometer.unsubscribe_event("intensity_measurement_event")
```

One can also supply multiple callbacks to be executed in series or concurrently, schedule an async callback etc., see [events section](./events.md#subscription) for further details.

### observe and unobserve properties

Observing properties works similarly to event subscriptions, provided the property was specified as [`observable`](properties/arguments.md#observable) on the server side.

To observe a property:

```py title="observe_property()" linenums="1"
def update_plot(event: SSE):
    plt.clf()  # Clear the current figure
    plt.plot(x_axis, event.data, color='red', linewidth=2)
    plt.title(f'Live Spectrum - last updated {datetime.now().isoformat()}')

spectrometer.observe_property("last_intensity", callback=update_plot)
```

To unobserve a property:

```py title="unobserve_property()" linenums="1"
spectrometer.unobserve_property("last_intensity")
```

Once again, to customize callback scheduling, see [events section](./events.md#subscription) for further details.

### customizations

##### foreign attributes on client

Normally, there cannot be user defined attributes on the `ObjectProxy` as the attributes on the client must mimic the available properties, actions and events on the server. An accidental setting of an unknown property must raise an `AttributeError`, when not found on the server, instead of silently setting said property on the client itself:

```py title="foreign attributes raise AttributeError" linenums="1"
spectrometer = ClientFactory.zmq(
    server_id="test-server", thing_id="my-thing", access_point="IPC"
)
spectrometer.serial_num = 5  # raises AttributeError
# when server does not have property serial_num
```

The requirement for this behaviour is due to Python's duck typing. If one intends to set a property named `foo`, and instead types it as `fooo` (misspelt), it is better to raise an error instead of silently setting a new attribute `fooo` on the client.

One can overcome this by setting `allow_foreign_attributes` to `True`:

```py title="foreign attributes allowed" linenums="1"
spectrometer_proxy = ClientFactory.zmq(
    server_id="test-server",
    thing_id="my-thing",
    access_point="IPC",
    allow_foreign_attributes=True,
)
spectrometer_proxy.serial_num = 5  # OK!!
# even when the server does not have property serial_num
```

##### controlling timeouts for non-responsive server

For invoking any operation (say property read/write & action call), two types of timeouts can be configured:

- `invokation_timeout` - the amount of time the server has to wait for an operation to be scheduled
- `execution_timeout` - the amount of time the server has to complete the operation once scheduled

When the `invokation_timeout` expires, the operation is guaranteed to be never executed. When the `execution_timeout` expires, the operation is scheduled but returns without the expected response. In both cases, a `TimeoutError` is raised on the client specifying the timeout type. If an operation is scheduled but not completed within the `execution_timeout`, the server may still complete the operation but client does not know about it.

```py title="timeout specification" linenums="1"
# wait only for 10 seconds for server to respond per call
spectrometer_proxy = ClientFactory.zmq(
    server_id="test-server",
    thing_id="my-thing",
    access_point="IPC",
    invokation_timeout=10,
    execution_timeout=10,
)
```

> Currently only a global customization of these values is supported. In future, one may be able to specify timeouts per operation.

<!-- #### change handshake timeout

Before sending the first message to the server, a handshake is always done explicitly to not lose messages on the socket.
This is an artifact of ZMQ (which also does its own handshake). `handshake_timeout` controls how long to look for the server,
in case the server takes a while to boot.

```py title="timeout" linenums="1"
    server_id="test-server",
    thing_id="my-thing",
```

Default value is 1 minute. A `ConnectionError` is raised if the server cannot be contacted.

One can also delay contacting the server by setting `load_thing` to False. But one has to manually perform the `handshake` later
before loading the server resources:

```py title="timeout" linenums="1"
    access_point="IPC",
    allow_foreign_attributes=True,
)
spectrometer_proxy.serial_num = 5  # OK!!
# even when the server does not have property serial_num

```

If one is completely sure that server is online, one may drop the manual handshake.  -->
