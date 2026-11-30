require "test_helper"
require_relative "../../support/role_security_test_helpers"

module LesliShield
    class UserRoleIntegrityTest < ActiveSupport::TestCase
        include RoleSecurityTestHelpers

        setup do
            @context = insert_account_context("assignment-integrity")
            @user = @context.fetch(:user)
            @role = insert_role(@context, name: "Support", permission_level: 50)
        end

        test "database rejects duplicate active assignments even without model validation" do
            assign_role(@user, @role)

            assert_raises(ActiveRecord::RecordNotUnique) do
                User::Role.transaction(requires_new: true) { insert_assignment }
            end
        end

        test "removed roles can be assigned again without restoring old history" do
            service = UserRoleService.new(@user, @user)
            original = service.create(@role.id)
            assert_equal original.id, service.create(@role.id).id
            service.destroy(original.id)

            replacement = service.create(@role.id)
            refute_equal original.id, replacement.id
            assert original.reload.deleted_at
            assert_equal 1, @user.user_roles.where(role: @role).count
            assert_equal 2, User::Role.with_deleted.where(user: @user, role: @role).count
        end

        test "database requires both references" do
            [:user_id, :role_id].each do |column|
                assert_raises(ActiveRecord::NotNullViolation) do
                    User::Role.transaction(requires_new: true) do
                        insert_assignment(column => nil)
                    end
                end
            end
        end

        private

        def insert_assignment(attributes = {})
            User::Role.insert_all!([{
                user_id: @user.id, role_id: @role.id,
                created_at: Time.current, updated_at: Time.current
            }.merge(attributes)]).rows.first.first
        end
    end
end
