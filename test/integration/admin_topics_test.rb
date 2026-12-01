require "test_helper"

class AdminTopicsTest < ActionDispatch::IntegrationTest
  test "visitors can browse topics but cannot manage them" do
    topic = Topic.create!(title: "Announcements", description: "News and updates.")

    get topics_path
    assert_response :success
    assert_select "a[href=?]", topic_path(topic), text: "Announcements"

    get admin_topics_path
    assert_redirected_to login_path
  end

  test "a regular user cannot manage topics" do
    sign_in User.create!(username: "member", email: "member@example.com", password: "password123")

    get admin_topics_path

    assert_redirected_to root_path
    follow_redirect!
    assert_select "[role=status]", /Administrator access is required/
  end

  test "an administrator can create and delete topics" do
    sign_in User.create!(username: "admin_user", email: "admin@example.com", password: "password123", admin: true)

    assert_difference("Topic.count", 1) do
      post admin_topics_path, params: { topic: { title: "Introductions", description: "Say hello." } }
    end
    assert_redirected_to admin_topics_path
    topic = Topic.find_by!(title: "Introductions")

    assert_difference("Topic.count", -1) do
      delete admin_topic_path(topic)
    end
    assert_redirected_to admin_topics_path
  end

  test "invalid topics are not created" do
    sign_in User.create!(username: "admin_user", email: "admin@example.com", password: "password123", admin: true)

    assert_no_difference("Topic.count") do
      post admin_topics_path, params: { topic: { title: "", description: "" } }
    end

    assert_response :unprocessable_entity
    assert_select "[role=alert]"
  end

  private

  def sign_in(user)
    post login_path, params: { email: user.email, password: "password123" }
  end
end
