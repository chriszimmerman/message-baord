require "test_helper"

class PostTest < ActiveSupport::TestCase
  test "requires a title and body and limits their lengths" do
    topic = Topic.create!(title: "Discussion")
    user = User.create!(username: "member", email: "member@example.com", password: "password123")

    assert_not Post.new(topic: topic, user: user, title: " ", body: "Content").valid?
    assert_not Post.new(topic: topic, user: user, title: "x" * 201, body: "Content").valid?
    assert_not Post.new(topic: topic, user: user, title: "Title", body: " ").valid?
    assert_not Post.new(topic: topic, user: user, title: "Title", body: "x" * 5_001).valid?
  end
end
