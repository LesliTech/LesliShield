require "test_helper"

class ShieldNoIndexTest < ActionDispatch::IntegrationTest
    test "public authentication pages request no indexing" do
        [new_user_session_path, new_user_registration_path, new_user_password_path,
         new_user_confirmation_path].each do |path|
            get path
            assert_response :success
            assert_select 'head meta[name="robots"][content="noindex, nofollow"]', count: 1
        end
    end

    test "protected Shield routes do not receive a new indexing header" do
        [lesli_shield.profile_path, lesli_shield.roles_path, lesli_shield.root_path].each do |path|
            get path
            assert_response :redirect
            assert_nil response.headers["X-Robots-Tag"], path
        end
    end
end
