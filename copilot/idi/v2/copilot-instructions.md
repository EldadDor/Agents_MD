# Corporate local development policy

## Scope
- Apply to local Windows development operations only. Remote hosts have independent network and tool configurations.

## Proxy policy
- Preserve the corporate proxy environment inherited at session startup.
- Use the configured proxy for permitted external Internet access and direct connections for internal corporate services.
- For pip, npm, Maven and equivalent invocations, remove HTTP_PROXY, HTTPS_PROXY and ALL_PROXY (including case variants where applicable) only within an isolated child process. Preserve NO_PROXY and unrelated environment variables.
- Apply this rule to indirect invocations through scripts and build tools as well. If isolation cannot be guaranteed, stop and report it.
- Never change parent-session proxy variables, persistent environment variables, system proxy settings or registry settings.

## Dependency management
- Use existing global, user and project tool configurations. Resolve packages, dependencies and plugins exclusively through approved internal Artifactory repositories.
- pip: use the configured index `http://artifactory:8081/artifactory/api/pypi/pypi-virtual/simple`.
- npm: use the configured registry `http://artifactory:8080/artifactory/api/npm/npm-repo`.
- Maven: use existing settings, profiles, mirrors, repositories and plugin repositories. Preserve local repository `C:\config\.m3\repository`.
- Do not override repository URLs, add external sources, bypass existing settings or expose credentials.
- Do not modify pip, npm or Maven configuration, authentication or TLS verification settings without explicit approval.
- If an effective configuration conflicts with this policy, an internal repository is unavailable, or a tool attempts external dependency resolution, stop and report it. Never fall back to public repositories or the external proxy.
- Obtain explicit approval before publishing or deploying artifacts.
