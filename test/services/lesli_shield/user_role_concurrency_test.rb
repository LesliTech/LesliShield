require "test_helper"
require "timeout"
require_relative "../../support/role_security_test_helpers"

module LesliShield
    class UserRoleConcurrencyTest < ActiveSupport::TestCase
        include RoleSecurityTestHelpers

        self.use_transactional_tests = false

        test "simultaneous assignments return the same active row on PostgreSQL" do
            skip "Requires PostgreSQL concurrent writers" unless ActiveRecord::Base.connection.adapter_name == "PostgreSQL"

            @context = insert_account_context("assignment-concurrency")
            @role = insert_role(@context, name: "Support", permission_level: 50)
            user_id = @context.fetch(:user).id
            role_id = @role.id
            ready = Queue.new
            start = Queue.new
            # Both requests must have observed the missing assignment before
            # either inserts it, exercising find_or_create_by!'s unique retry.
            barrier = proc do |assignment|
                if assignment.user_id == user_id && assignment.role_id == role_id
                    ready << true
                    Timeout.timeout(10) { start.pop }
                end
            end
            User::Role.set_callback(:create, :before, barrier)

            attempts = 2.times.map do
                Thread.new do
                    ActiveRecord::Base.connection_pool.with_connection do
                        user = Lesli::User.find(user_id)
                        UserRoleService.new(user, user).create(role_id)
                    end
                end
            end
            Timeout.timeout(10) { 2.times { ready.pop } }
            2.times { start << true }
            assignments = attempts.map(&:value)

            assert_equal assignments.first.id, assignments.last.id
            assert_equal 1, User::Role.where(user_id: user_id, role_id: role_id).count
        ensure
            2.times { start << true } if start
            attempts&.each(&:join)
            User::Role.skip_callback(:create, :before, barrier) if barrier
        end

        teardown do
            if @context
                user_id = @context.fetch(:user).id
                role_ids = [@role&.id, @context.fetch(:manager_role).id].compact
                User::Role.unscoped.where(user_id: user_id).delete_all!
                Lesli::Role.unscoped.where(id: role_ids).delete_all!
                Lesli::User.unscoped.where(id: user_id).delete_all!
                account_id = @context.fetch(:account).id
                LesliAudit::Account.unscoped.where(account_id: account_id).delete_all! if defined?(LesliAudit)
                LesliBell::Account.unscoped.where(account_id: account_id).delete_all! if defined?(LesliBell)
                Lesli::Account.unscoped.where(id: account_id).delete_all!
            end
        end
    end
end
