require "test_helper"

class PostTest < ActiveSupport::TestCase
  test "requires a body and limits its length" do
    topic = Topic.create!(title: "Discussion")
    user = User.create!(username: "member", email: "member@example.com", password: "password123")

    assert_not Post.new(topic: topic, user: user, body: " ").valid?
    assert_not Post.new(topic: topic, user: user, body: "x" * 5_001).valid?
  end
end
