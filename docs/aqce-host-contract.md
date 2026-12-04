# AQCE host integration contract

Liqxanmod is a Linux kernel distribution/build project, not a quantum-computing provider. Its AQCE integration is limited to preserving and exposing verified host/kernel compatibility metadata that LKF/LKM may consume for local simulator planning.

- Do not add provider SDKs, quantum credentials, QPU submission clients, billing code or a second scheduler here.
- Do not claim kernel-level quantum acceleration or QPU access based on CPU/GPU presence.
- Any CPU/GPU flags must be evidence-backed, architecture-specific and tied to the exact kernel configuration/build.
- Local simulator selection remains userspace functionality and must be optional.
- Remote provider capabilities come from the provider adapter, not the kernel build.

No kernel configuration, build, package, release, installation or host change is authorized by this integration note.
