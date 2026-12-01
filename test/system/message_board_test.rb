require "application_system_test_case"

class MessageBoardTest < ApplicationSystemTestCase
  test "members can post and comment, and administrators can ban with a reason" do
    administrator = User.create!(
      username: "moderator",
      email: "moderator@example.com",
      password: "password123",
      admin: true
    )

    visit new_registration_path
    fill_in "Username", with: "board_member"
    fill_in "Email", with: "member@example.com"
    fill_in "Password", with: "password123"
    fill_in "Password confirmation", with: "password123"
    click_button "Sign up"
    assert_text "Topics"

    click_on "Log out"
    sign_in(administrator)
    visit admin_topics_path
    fill_in "Title", with: "Introductions"
    fill_in "Description", with: "A place for conversation."
    click_on "Create topic"
    assert_text "Introductions"

    click_on "Log out"
    sign_in(User.find_by!(username: "board_member"))
    click_on "Introductions"
    click_on "Create new Post"
    fill_in "Post title", with: "A member introduction"
    fill_in "Post content", with: "A post from a new member"
    click_on "Publish post"
    assert_text "A post from a new member"
    fill_in "Your comment", with: "A friendly reply"
    click_on "Add comment"
    assert_text "A friendly reply"
    click_on "My profile"
    assert_text "board_member's profile"
    assert_text "A post from a new member"

    click_on "Log out"
    sign_in(administrator)
    visit admin_users_path
    fill_in "Reason for banning board_member", with: "Repeated harassment"
    click_on "Ban user"
    assert_text "Banned: Repeated harassment"

    click_on "Log out"
    sign_in(User.find_by!(username: "board_member"))
    click_on "My profile"
    assert_text "This user is banned. Reason: Repeated harassment"
    assert_text "A post from a new member"
  end

  private

  def sign_in(user)
    visit login_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password123"
    click_button "Log in"
  end
end
