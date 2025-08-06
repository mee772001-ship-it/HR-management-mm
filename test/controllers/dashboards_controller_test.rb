require "test_helper"

class DashboardsControllerTest < ActionDispatch::IntegrationTest
  test "should get admin" do
    get dashboards_admin_url
    assert_response :success
  end

  test "should get manager" do
    get dashboards_manager_url
    assert_response :success
  end

  test "should get staff" do
    get dashboards_staff_url
    assert_response :success
  end
end
