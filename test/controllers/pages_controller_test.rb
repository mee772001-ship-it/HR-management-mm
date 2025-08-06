require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "should get bootstrap_test" do
    get pages_bootstrap_test_url
    assert_response :success
  end
end
