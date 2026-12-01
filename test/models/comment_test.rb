require "test_helper"

class CommentTest < ActiveSupport::TestCase
  test "requires a body and limits its length" do
    topic = Topic.create!(title: "Discussion")
    post_user = User.create!(username: "poster", email: "poster@example.com", password: "password123")
    comment_user = User.create!(username: "commenter", email: "commenter@example.com", password: "password123")
    post = Post.create!(topic: topic, user: post_user, title: "A post", body: "Post content")

    assert_not Comment.new(post: post, user: comment_user, body: " ").valid?
    assert_not Comment.new(post: post, user: comment_user, body: "x" * 2_001).valid?
  end
end
