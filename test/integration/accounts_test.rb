require "test_helper"

class AccountsTest < ActionDispatch::IntegrationTest
  test "a visitor can register and receives a signed-in session" do
    assert_difference("User.count", 1) do
      post registration_path, params: { user: {
        username: "new_member",
        email: "member@example.com",
        password: "password123",
        password_confirmation: "password123"
      } }
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
    assert_select ".site-header", /new_member/
  end

  test "registration errors are shown without creating an account" do
    assert_no_difference("User.count") do
      post registration_path, params: { user: {
        username: "ab",
        email: "invalid",
        password: "short",
        password_confirmation: "mismatch"
      } }
    end

    assert_response :unprocessable_entity
    assert_select "[role=alert]"
  end

  test "a user can log in and log out" do
    User.create!(username: "member", email: "member@example.com", password: "password123")

    post login_path, params: { email: "MEMBER@example.com", password: "password123" }
    assert_redirected_to root_path
    follow_redirect!
    assert_select ".site-header", /member/

    delete logout_path
    assert_redirected_to root_path
    follow_redirect!
    assert_select "a", "Log in"
  end

  test "invalid credentials do not create a signed-in session" do
    User.create!(username: "member", email: "member@example.com", password: "password123")

    post login_path, params: { email: "member@example.com", password: "incorrect" }

    assert_response :unprocessable_entity
    assert_select "[role=status]", /Invalid email or password/
  end
end
