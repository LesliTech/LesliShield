require "test_helper"

module Users
    class SessionsTest < ActionDispatch::IntegrationTest
        setup do
            reset!
            @original_path_after_login = Lesli.config.shield[:path_after_login]
            Lesli.config.shield[:path_after_login] = "/dashboard"
        end

        teardown do
            Lesli.config.shield[:path_after_login] = @original_path_after_login
        end

        test "signs in an eligible user and creates the application session" do
            user = create_login_user

            assert_difference(
                -> { LesliShield::User::Session.where(user_id: user.id).count },
                1
            ) do
                post "/login", params: login_params_for(user)
            end

            assert_response :see_other
            assert_redirected_to "/dashboard"
            assert request.session[:user_session_id]
            assert_nil request.session[:time_zone]
            assert_nil user.reload.time_zone
        end

        test "login ignores submitted timezones and preserves the profile preference" do
            user = create_login_user
            user.update!(time_zone: "Europe/Berlin")
            [nil, "America/Guatemala", "Invalid/Timezone"].each do |zone|
                reset!
                post "/login", params: login_params_for(user, time_zone: zone)

                assert_response :see_other
                assert request.session[:user_session_id]
                assert_nil request.session[:time_zone]
                assert_equal "Europe/Berlin", user.reload.time_zone
            end
        end

        test "rejects an ineligible user before creating the application session" do
            user = create_login_user(active: false)

            assert_no_difference(
                -> { LesliShield::User::Session.where(user_id: user.id).count }
            ) do
                post "/login", params: login_params_for(user)
            end

            assert_response :found
            assert_redirected_to new_user_session_path
            assert_nil request.session[:user_session_id]
            assert_nil request.session[:time_zone]
        end

        test "preserves the requested destination after invalid credentials" do
            user = create_login_user

            assert_difference(
                -> { user.reload.failed_attempts },
                1
            ) do
                assert_no_difference(
                    -> { LesliShield::User::Session.where(user_id: user.id).count }
                ) do
                    post "/login", params: login_params_for(
                        user,
                        password: "incorrect-password",
                        redirect: "/reports"
                    )
                end
            end

            assert_response :unprocessable_content
            assert_select(
                'input[name="user[redirect]"][value="/reports"]',
                count: 1
            )
            assert_nil request.session[:user_session_id]
            assert_nil request.session[:time_zone]
            assert_select 'input[name="user[time_zone]"]', count: 0
        end

        test "rejects a user without roles with CSRF enabled and allows a fresh login" do
            original_forgery_protection = ActionController::Base.allow_forgery_protection
            ActionController::Base.allow_forgery_protection = true
            user = create_login_user
            user.user_roles.destroy_all
            get new_user_session_path
            token = css_select('input[name="authenticity_token"]').first["value"]

            assert_no_difference(-> { LesliShield::User::Session.where(user_id: user.id).count }) do
                post "/login", params: login_params_for(user).merge(authenticity_token: token)
            end

            assert_redirected_to new_user_session_path
            assert_nil request.session[:user_session_id]
            assert_nil request.session["warden.user.user.key"]
            follow_redirect!
            assert_response :success

            eligible_user = create_login_user
            fresh_token = css_select('input[name="authenticity_token"]').first["value"]
            post "/login", params: login_params_for(eligible_user).merge(authenticity_token: fresh_token)
            assert_redirected_to "/dashboard"
            assert request.session[:user_session_id]
        ensure
            ActionController::Base.allow_forgery_protection = original_forgery_protection
        end

        private

        def create_login_user(active: true)
            identifier = SecureRandom.hex(8)
            account = create_account(identifier)
            role = create_role(account, identifier)
            user = Lesli::User.create!(
                account: account,
                active: active,
                confirmed_at: Time.current,
                email: "login-#{identifier}@example.com",
                password: "password-123",
                password_confirmation: "password-123"
            )

            LesliShield::User::Role.create!(
                user_id: user.id,
                role_id: role.id
            )

            user
        end

        def create_account(identifier)
            Lesli::Account.create!(
                name: "Login test",
                email: "account-#{identifier}@example.com",
                status: "active"
            )
        end

        def create_role(account, identifier)
            name = "login-role-#{identifier}"
            timestamp = Time.current

            Lesli::Role.insert_all!([{
                account_id: account.id,
                active: true,
                name: name,
                code: name,
                permission_level: 10,
                created_at: timestamp,
                updated_at: timestamp
            }])

            Lesli::Role.find_by!(account: account, name: name)
        end

        def login_params_for(user, password: "password-123", redirect: nil, time_zone: "America/Guatemala")
            {
                user: {
                    email: user.email,
                    password: password,
                    redirect: redirect,
                    time_zone: time_zone
                }
            }
        end
    end
end
