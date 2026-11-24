The repository is at `/workspace/django-jaiminho`. Resolve this GitHub issue:

# Allow multistream parallel relaying

## Description
Currently, the library processes relayed events in a single flow. As the volume of events grows or when different events have different processing requirements, it becomes necessary to process them in parallel or isolate them from one another.

I propose adding support for "streams" to allow multistream parallel relaying. This would enable users to categorize events into specific streams and run separate relay processes for each stream.

## Proposed Solution

### 1. Relay per stream decorator
Different streams can have different requirements. We should be able to save separate events per stream by using a new `@save_to_outbox_stream` decorator.

**Example Usage:**

```python
@save_to_outbox_stream("my-stream")
def any_external_call(payload, **kwargs):
    # do something
    pass
```

### 2. Update Relay Command
The `relay_event` management command should be updated to accept a stream filter option. This allows the relay loop to process only events belonging to a specific stream.

**Example Command:**

```shell
python manage.py relay_event True 0.1 my-stream
```

In this example:
*   `True` is the option for `run_in_loop`
*   `0.1` is the `loop_interval`
*   `my-stream` is the new `stream` name argument.

If the stream argument is not provided, the command should default to existing behavior (relaying all events or a default stream).

## Additional detail
The tests for this change rely on these exact names and values, which the solution must provide: `EXAMPLE_STREAM`, `notify_to_stream`, `2022`.
