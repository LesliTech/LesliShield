# frozen_string_literal: true

require "test_helper"
require_relative "../support/role_security_test_helpers"

module LesliShield
    class IndexPaginationTest < ActionDispatch::IntegrationTest
        include Devise::Test::IntegrationHelpers
        include RoleSecurityTestHelpers

        setup do
            @context = insert_account_context("pagination")
            user = @context.fetch(:user)
            user.update_columns(confirmed_at: Time.current)
            sign_in user
        end

        test "role pagination keeps the current filters" do
            grant_privilege(@context, controller: "lesli_shield/roles", action: "index")
            insert_role(@context, name: "Editor A", permission_level: 10)
            insert_role(@context, name: "Editor B", permission_level: 10)

            get lesli_shield.roles_path, params: { search: "Editor", perPage: 1 }
            assert_response :success
            next_page = lesli_shield.roles_path(search: "Editor", page: 2, perPage: 1)
            assert_select "turbo-frame#shield_roles[data-turbo-action='advance']" do
                assert_select "nav a[href=?]:not([data-turbo-frame])", next_page
                assert_select "tbody a[data-turbo-frame='_top']", minimum: 1
            end
            first_page = css_select("tbody").text

            get next_page, headers: { "Turbo-Frame" => "shield_roles" }
            assert_response :success
            assert_select "turbo-frame#shield_roles tbody tr", count: 1
            assert_not_equal first_page, css_select("tbody").text
            assert_select "turbo-frame#shield_roles nav a[href=?]", lesli_shield.roles_path(search: "Editor", page: 1, perPage: 1)
        end

        test "paginates account users and keeps the page size in both directions" do
            grant_privilege(@context, controller: "lesli_shield/users", action: "index")
            Lesli::User.create!(account: @context.fetch(:account), first_name: "Second", last_name: "User",
                email: "second@example.test", password: "test-password-123", confirmed_at: Time.current)

            get lesli_shield.users_path, params: { perPage: 1 }
            assert_response :success
            next_page = lesli_shield.users_path(page: 2, perPage: 1)
            assert_select "turbo-frame#shield_users[data-turbo-action='advance']" do
                assert_select "tbody tr", count: 1
                assert_select "tbody a[data-turbo-frame='_top']", minimum: 1
                assert_select "nav a[href=?]:not([data-turbo-frame])", next_page
            end
            first_page = css_select("tbody").text

            get next_page, headers: { "Turbo-Frame" => "shield_users" }
            assert_response :success
            assert_select "turbo-frame#shield_users tbody tr", count: 1
            assert_not_equal first_page, css_select("tbody").text
            assert_select "nav a[href=?]", lesli_shield.users_path(page: 1, perPage: 1)
            assert_select "nav a[href=?]", lesli_shield.users_path(page: 3, perPage: 1), count: 0
        end
    end
end
