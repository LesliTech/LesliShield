<div align="center">
    <h1 align="center">
        <img width="100" alt="LesliShield" src="./app/assets/images/lesli_shield/shield-logo.svg" />
    </h1>
    <h3 align="center">Authentication and authorization for the Lesli Framework.</h3>
</div>

<br />

<div align="center">
    <a target="_blank" href="https://github.com/LesliTech/LesliShield/actions/workflows/lesli-ci-engine.yaml">
        <img alt="LesliShield test status" src="https://img.shields.io/github/actions/workflow/status/LesliTech/LesliShield/lesli-ci-engine.yaml?branch=master&style=for-the-badge&logo=github&label=tests">
    </a>
    <a target="_blank" href="https://rubygems.org/gems/lesli_shield">
        <img alt="Gem Version" src="https://img.shields.io/gem/v/lesli_shield?style=for-the-badge&logo=ruby">
    </a>
    <a target="_blank" href="https://codecov.io/github/LesliTech/LesliShield">
        <img alt="Codecov" src="https://img.shields.io/codecov/c/github/LesliTech/LesliShield?style=for-the-badge&logo=codecov">
    </a>
    <a target="_blank" href="https://sonarcloud.io/project/overview?id=LesliTech_LesliShield">
        <img alt="Sonar Quality Gate" src="https://img.shields.io/sonar/quality_gate/LesliTech_LesliShield?server=https%3A%2F%2Fsonarcloud.io&style=for-the-badge&logo=sonarqubecloud&label=Quality">
    </a>
</div>

<br />

<div align="center">
    <img
        style="width:100%;max-width:800px;border-radius:6px;"
        alt="LesliShield security administration"
        src="./docs/images/screenshot.png" />
</div>

---

<br />

## Introduction

LesliShield is the official authentication and authorization engine for the [Lesli Framework](https://github.com/LesliTech/Lesli).

It centralizes account security, role-based access control, and user onboarding for Lesli applications.

<br />

## Features

- Authentication and session management
- Self-service profile and password management
- Role-based access control
- Permission and privilege administration
- Account-scoped security policies
- User invitations and onboarding

<br />

## Try LesliShield

- [Try the online demo](https://demo.lesli.dev/)
- [Run the Docker demo](https://github.com/LesliTech/lesli-docker-demo)

<br />

## Quick Start

### Requirements

- A Rails application with [Lesli](https://rubygems.org/gems/lesli)
- SQLite by default, or PostgreSQL when preferred by the host application

### Install LesliShield

Add the engine to the host Rails application and prepare its database:

```shell
bundle add lesli_shield
bin/rails lesli:db:prepare
```

### Mount the engine

Applications using Lesli's standard router mount LesliShield automatically at `/shield`:

```ruby
# config/routes.rb
Rails.application.routes.draw do
    Lesli::Router.mount(self)
end
```

If the application does not use the standard Lesli router, mount the engine directly:

```ruby
# config/routes.rb
Rails.application.routes.draw do
    mount LesliShield::Engine => "/shield"
end
```

Start Rails and visit [http://127.0.0.1:3000/shield](http://127.0.0.1:3000/shield):

```shell
bin/rails server
```

<br />

## Development

Clone LesliShield into the host application's `engines` directory:

```shell
cd RailsApp
mkdir -p engines
git clone https://github.com/LesliTech/LesliShield.git engines/LesliShield
```

Reference the local engine from the host application's `Gemfile`:

```ruby
gem "lesli_shield", path: "engines/LesliShield"
```

Install dependencies, prepare the host database, and start Rails:

```shell
bundle install
bin/rails lesli:db:prepare
bin/rails server
```

### User-role assignment integrity

The original migration `0801110110` requires a user and role for every assignment and adds a
unique index for active `(user_id, role_id)` pairs. Soft-deleted assignments remain
as history, and the same role can be assigned again after removal.

This pre-production schema change applies when creating the table from migrations.
Existing development databases must be rebuilt to pick up the constraints.

### Tests

From a complete Lesli development workspace, run the engine test suite from the LesliShield directory:

```shell
cd engines/LesliShield
bundle exec rake test
```

The standalone suite does not require LesliAudit or LesliBell. Test account
helpers initialize those workspaces only when the engines are loaded. Tests
that inspect persisted audit events are skipped without LesliAudit; role CRUD,
permission checks, privilege compilation, and rollback tests still run.

To verify audit persistence with the optional engines installed, run from the
LesliBuilder root using its bundle and a dedicated test database:

```shell
RAILS_ENV=test bundle exec bin/rails test engines/LesliShield/test/services/lesli_shield/role_audit_test.rb engines/LesliShield/test/services/lesli_shield/role_privilege_deployment_service_test.rb
```

<br />

## Documentation

- [Lesli website](https://www.lesli.dev/)
- [Documentation](https://www.lesli.dev/engines/shield)
- [User profile](https://www.lesli.dev/engines/shield/profile/overview)
- [Release notes](https://github.com/LesliTech/LesliShield/releases)
- [Issue tracker](https://github.com/LesliTech/LesliShield/issues)
- [Source code](https://github.com/LesliTech/LesliShield)

<br />

## Community

- [X: @LesliTech](https://x.com/LesliTech)
- [hello@lesli.tech](mailto:hello@lesli.tech)
- [https://www.lesli.tech](https://www.lesli.tech)

<br />

## License

Copyright (c) 2026, Lesli Technologies, S. A.

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program. If not, see [https://www.gnu.org/licenses/](https://www.gnu.org/licenses/).

The complete license text is available in the [license file](./license).

---

<br />
<br />

<div align="center">
    <img width="80" alt="Lesli icon" src="https://cdn.lesli.tech/lesli/brand/app-icon.svg" />
    <h3 align="center">The Open-Source SaaS Development Framework for Ruby on Rails.</h3>
</div>
