require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "normalizes identity and securely stores passwords" do
    user = User.create!(username: "  Board_User ", email: " USER@example.com ", password: "password123")

    assert_equal "Board_User", user.username
    assert_equal "user@example.com", user.email
    assert_not_equal "password123", user.password_digest
    assert user.authenticate("password123")
  end

  test "requires a valid username, email, and sufficiently long password" do
    user = User.new(username: "ab", email: "invalid", password: "short")

    assert_not user.valid?
    assert_includes user.errors.attribute_names, :username
    assert_includes user.errors.attribute_names, :email
    assert_includes user.errors.attribute_names, :password
  end

  test "username and email are unique without regard to case" do
    User.create!(username: "FirstUser", email: "first@example.com", password: "password123")
    duplicate = User.new(username: "firstuser", email: "FIRST@example.com", password: "password123")

    assert_not duplicate.valid?
    assert_includes duplicate.errors.attribute_names, :username
    assert_includes duplicate.errors.attribute_names, :email
  end

  test "banning requires a reason and records the ban time" do
    user = User.create!(username: "member", email: "member@example.com", password: "password123")

    assert_raises(ActiveRecord::RecordInvalid) { user.ban!("") }
    user.ban!("Repeated harassment")

    assert user.banned?
    assert_equal "Repeated harassment", user.ban_reason
    assert_not_nil user.banned_at
  end
end
