The repository is at `/workspace/pyapacheatlas`. Resolve this GitHub issue:

# Title: Enhance `upload_typedefs` to handle mixed batches of new and existing types

## Description
I would like to request an improvement to the `upload_typedefs` method in the `AtlasClient`.

### Current Behavior
Currently, the `upload_typedefs` method is somewhat rigid regarding the state of the types being uploaded:
*   If `force_update=False` (default), it assumes all types are **new** and attempts to create them. If any type in the batch already exists, the API call fails.
*   If `force_update=True`, it assumes all types **exist** and attempts to update them. If any type in the batch is new (does not exist yet), the API call fails (typically with a 404 or invalid request error).

### The Problem
This behavior makes it difficult to manage an evolving data model. Users often have a single definition file (e.g., a JSON file) that contains both updates to existing TypeDefs and definitions for completely new TypeDefs. Currently, the user must manually separate these into two different API calls, which is cumbersome.

### Proposed Feature
I propose that `upload_typedefs` be updated to intelligently handle a mixed batch of existing and new entity types when `force_update=True`.

**Desired Logic:**
1.  When `force_update=True`, the client should automatically look up the existing types in Atlas to determine which of the provided types are new and which are existing.
2.  The method should sort the batch into "new" and "existing" groups.
3.  **New types** should be inserted first.
4.  **Existing types** should be updated second.

**Error Handling Requirements:**
*   If there is an error during the insertion of **new types**, the method should stop immediately. Existing entities should **not** be updated in this case.
*   If the new types are inserted successfully but there is an error updating the **existing types**, the new types should remain inserted (the operation does not need to be fully transactional).

This enhancement would allow users to pass a single dictionary of TypeDefs containing both new and existing definitions without worrying about manual segregation.

## Additional detail
The tests for this change rely on these exact names and values, which the solution must provide: `_get_typedefs_header`, `name`.
