require "test_helper"

class AuthenticationStylesTest < ActiveSupport::TestCase
    test "packaged authentication CSS includes the shared notice and error styles" do
        %w[registrations sessions passwords confirmations invitations].each do |page|
            css = LesliShield::Engine.root.join("app/assets/stylesheets/lesli_shield/#{page}.css").read
            %w[bg-success-50 border-success-200 text-success-900 bg-danger-50 border-danger-200 text-danger-900].each do |utility|
                assert_match(/\.#{Regexp.escape(utility)}\s*\{/, css, "#{page} is missing #{utility}")
            end
        end
    end
end
