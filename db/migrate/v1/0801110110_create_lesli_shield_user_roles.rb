=begin

Lesli

Copyright (c) 2025, Lesli Technologies, S. A.

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program. If not, see http://www.gnu.org/licenses/.

Lesli · Ruby on Rails SaaS Development Framework.

Made with ♥ by LesliTech
Building a better future, one line of code at a time.

@contact  hello@lesli.tech
@website  https://www.lesli.tech
@license  GPLv3 http://www.gnu.org/licenses/gpl-3.0.en.html

// · ~·~     ~·~     ~·~     ~·~     ~·~     ~·~     ~·~     ~·~     ~·~
// · 
=end

class CreateLesliShieldUserRoles < ActiveRecord::Migration[6.0]
    def change
        create_table :lesli_shield_user_roles do |t|
            t.datetime :deleted_at, index: true
            t.timestamps
        end

        add_reference(:lesli_shield_user_roles, :user, null: false, foreign_key: { to_table: :lesli_users })
        add_reference(:lesli_shield_user_roles, :role, null: false, foreign_key: { to_table: :lesli_roles })

        # Preserve removed assignments as history, but allow only one active pair.
        add_index(:lesli_shield_user_roles, [:user_id, :role_id], unique: true, where: "deleted_at IS NULL", name: "idx_shield_user_roles_unique_active_assignment")
    end
end
