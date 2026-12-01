require "test_helper"

load Lesli::Engine.root.join("db", "seed", "xyz.rb")

module LesliShield
    class UserSeederTest < ActiveSupport::TestCase
        test "creates a user with Devise credentials and the requested role" do
            account = create_account
            email = "shield-seed-#{SecureRandom.hex(4)}@example.com"
            password = "InitialPassword123!"
            role = create_role(account, "owner")

            user = create_account_user(
                account: account,
                email: email,
                role_name: role.name,
                first_name: "Shield",
                last_name: "User",
                password: password
            )

            assert_respond_to user, :password=
            assert_respond_to user, :password_confirmation=
            assert_respond_to user, :skip_confirmation!
            assert user.valid_password?(password)
            assert_predicate user, :confirmed?
            assert_equal account, user.account
            assert_equal [role], user.roles.to_a
        end

        test "does not duplicate the user or role assignment" do
            account = create_account
            email = "shield-role-seed-#{SecureRandom.hex(4)}@example.com"
            password = "InitialPassword123!"
            role = create_role(account, "guest")

            2.times do
                create_account_user(
                    account: account,
                    email: email,
                    role_name: role.name,
                    first_name: "Shield",
                    last_name: "User",
                    password: password
                )
            end

            user = Lesli::User.find_by!(email: email)

            assert_equal 1, Lesli::User.where(email: email).count
            assert_equal 1, user.user_roles.where(role: role).count
        end

        test "production hides the initial password and explains recovery" do
            output = seed_output(environment: "production")
            refute_includes output, "SecretSeedPassword123!"
            assert_includes output, "Use password recovery"
        end

        test "development can display the initial password" do
            assert_includes seed_output(environment: "development"), "SecretSeedPassword123!"
        end

        test "explicit demo mode can display the initial password" do
            assert_includes seed_output(environment: "production", demo: true), "SecretSeedPassword123!"
        end

        test "other environments do not display the initial password" do
            refute_includes seed_output(environment: "staging"), "SecretSeedPassword123!"
        end

        private

        def seed_output(environment:, demo: false)
            original_environment = Rails.env
            original_demo = Lesli.config.demo
            Lesli.config.demo = demo
            account = create_account
            role = create_role(account, "owner")
            Rails.env = environment
            capture_io do
                create_account_user(
                    account: account,
                    email: "seed-output-#{SecureRandom.hex(4)}@example.com",
                    role_name: role.name,
                    first_name: "Seed",
                    last_name: "User",
                    password: "SecretSeedPassword123!"
                )
            end.join
        ensure
            Rails.env = original_environment
            Lesli.config.demo = original_demo
        end

        def create_account
            identifier = SecureRandom.hex(4)
            email = "shield-seed-account-#{identifier}@example.com"
            timestamp = Time.current

            Lesli::Account.insert_all!([{
                email: email,
                name: "Shield seed account",
                status: "active",
                created_at: timestamp,
                updated_at: timestamp
            }])

            Lesli::Account.find_by!(email: email)
        end

        def create_role(account, name)
            Lesli::Role.create!(
                account: account,
                active: true,
                name: name,
                permission_level: 10
            )
        end
    end
end
