# Versioning
API:
- Prefix all service endpoints with `/v1/` initially.
- Backward-compatible changes only in v1 (additive).

Events:
- Include {"type": "EventName", "version": 1}
- Additive evolution; do not repurpose fields.
