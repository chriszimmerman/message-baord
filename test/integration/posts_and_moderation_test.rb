require "test_helper"

class PostsAndModerationTest < ActionDispatch::IntegrationTest
  setup do
    @topic = Topic.create!(title: "Community")
    @author = User.create!(username: "author", email: "author@example.com", password: "password123")
    @commenter = User.create!(username: "commenter", email: "commenter@example.com", password: "password123")
    @admin = User.create!(username: "moderator", email: "moderator@example.com", password: "password123", admin: true)
  end

  test "signed-in users can publish posts and comments" do
    sign_in(@author)
    get topic_path(@topic)

    assert_select "a[href=?]", new_topic_post_path(@topic), text: "Create new Post"
    assert_select "input[name='post[title]']", 0
    assert_select "textarea[name='post[body]']", 0

    get new_topic_post_path(@topic)
    assert_select "input[name='post[title]']"
    assert_select "textarea[name='post[body]']"

    post topic_posts_path(@topic), params: { post: { title: "A thoughtful title", body: "A thoughtful post" } }

    assert_redirected_to topic_post_path(@topic, Post.last)
    post = Post.last
    assert_equal @author, post.user
    follow_redirect!
    assert_select "article.card h1", "A thoughtful title"
    assert_select "article.card", /A thoughtful post/

    sign_in(@commenter)
    get topic_post_path(@topic, post)
    assert_select "textarea[name='comment[body]']"
    assert_select "input[name='comment[title]']", 0
    assert_difference("Comment.count", 1) do
      post topic_post_comments_path(@topic, post), params: { comment: { body: "A helpful reply" } }
    end
    assert_redirected_to topic_post_path(@topic, post, anchor: "comments")
  end

  test "topic post listings show linked titles alongside their authors" do
    first_post = Post.create!(topic: @topic, user: @author, title: "First topic", body: "A thoughtful post")
    second_post = Post.create!(topic: @topic, user: @commenter, title: "Second topic", body: "Another thoughtful post")

    get topic_path(@topic)

    assert_response :success
    assert_select ".post-list > article.post-entry", 2
    assert_select "article.post-entry h3 a[href=?]", topic_post_path(@topic, first_post), text: first_post.title
    assert_select "article.post-entry h3 a[href=?]", topic_post_path(@topic, second_post), text: second_post.title
    assert_select "article.post-entry h3 a[href=?]", user_path(@author), text: @author.username
    assert_select "article.post-entry h3 a[href=?]", user_path(@commenter), text: @commenter.username

    get user_path(@author)
    assert_select "article.post-entry h3 a[href=?]", topic_post_path(@topic, first_post), text: first_post.title
    assert_select "article.post-entry", /A thoughtful post/
  end

  test "post content supports formatting and safe hyperlinks" do
    body = "**bold** *italic* __underlined__ ~~struck~~ [safe link](https://example.com) [unsafe](javascript:alert(1)) <script>alert('x')</script>"
    post = Post.create!(topic: @topic, user: @author, title: "Formatted post", body: body)
    sign_in(@author)

    get new_topic_post_path(@topic)

    assert_select "textarea[data-markdown-editor]"
    assert_select "textarea[data-markdown-preview='post-content-preview']"
    assert_select "#post-content-preview[aria-label='Formatted post preview']"
    assert_select "button[data-format=bold]"
    assert_select "button[data-format=italic]"
    assert_select "button[data-format=underline]"
    assert_select "button[data-format=strikethrough]"
    assert_select "button[data-format=link]"

    get topic_path(@topic)
    assert_select ".post-body.formatted-content strong", "bold"

    get topic_post_path(@topic, post)

    assert_select ".post-body.formatted-content strong", "bold"
    assert_select ".post-body em", "italic"
    assert_select ".post-body u", "underlined"
    assert_select ".post-body del", "struck"
    assert_select ".post-body a[href=?]", "https://example.com", text: "safe link"
    assert_select ".post-body a[href^='javascript:']", 0
    assert_select ".post-body script", 0

    get user_path(@author)

    assert_select ".post-body.formatted-content strong", "bold"
  end

  test "comments support formatted content and use the shared formatting editor" do
    post = Post.create!(topic: @topic, user: @author, title: "Formatted post", body: "Post body")
    Comment.create!(post: post, user: @commenter,
      body: "**bold comment** *italic comment* __underlined comment__ ~~struck comment~~ [safe link](https://example.com)")
    sign_in(@author)

    get topic_post_path(@topic, post)

    assert_select "textarea[data-markdown-editor][data-markdown-preview='comment-content-preview']"
    assert_select "button[data-format=bold]"
    assert_select "button[data-format=italic]"
    assert_select "button[data-format=underline]"
    assert_select "button[data-format=strikethrough]"
    assert_select "button[data-format=link]"
    assert_select "#comment-content-preview[aria-label='Formatted comment preview']"
    assert_select ".comment-body.formatted-content strong", "bold comment"
    assert_select ".comment-body.formatted-content em", "italic comment"
    assert_select ".comment-body.formatted-content u", "underlined comment"
    assert_select ".comment-body.formatted-content del", "struck comment"
    assert_select ".comment-body.formatted-content a[href=?]", "https://example.com", text: "safe link"
  end

  test "loaded frontend bundle includes live preview and formatting controls" do
    sign_in(@author)
    get topic_path(@topic)

    bundle_path = css_select('script[src*="message_board"]').first["src"]
    get bundle_path

    assert_response :success
    assert_includes response.body, "renderMarkdownPreview"
    assert_includes response.body, "formatSelection"
  end

  test "visitors must sign in before creating content" do
    get new_topic_post_path(@topic)
    assert_redirected_to login_path

    assert_no_difference("Post.count") do
      post topic_posts_path(@topic), params: { post: { title: "Anonymous post", body: "Post content" } }
    end

    assert_redirected_to login_path
  end

  test "invalid posts re-render the dedicated post form" do
    sign_in(@author)

    assert_no_difference("Post.count") do
      post topic_posts_path(@topic), params: { post: { title: "", body: "" } }
    end

    assert_response :unprocessable_entity
    assert_select "h1", "Create new Post"
    assert_select "input[name='post[title]']"
    assert_select "textarea[name='post[body]']"
    assert_select ".error-messages"
  end

  test "administrator bans preserve and label posts and profile status" do
    post = Post.create!(topic: @topic, user: @author, title: "Before the ban", body: "A post before the ban")
    sign_in(@admin)

    get admin_users_path
    assert_response :success
    assert_select "textarea[name=reason]"
    post ban_admin_user_path(@author.id), params: { reason: "Repeated harassment" }

    assert_redirected_to admin_users_path
    assert_equal 1, @author.posts.count
    assert @author.reload.banned?

    get topic_path(@topic)
    assert_select ".banned-label", /BANNED/
    assert_select ".ban-reason", "Repeated harassment"

    get user_path(@author)
    assert_select "h1", "author's profile"
    assert_select ".banned-label", /This user is banned. Reason: Repeated harassment/
    assert_select "a[href=?]", topic_post_path(@topic, post)
  end

  test "banned users cannot publish posts or comments" do
    existing_post = Post.create!(topic: @topic, user: @commenter, title: "Existing post", body: "Existing content")
    @author.ban!("Repeated harassment")
    sign_in(@author)

    assert_no_difference("Post.count") do
      post topic_posts_path(@topic), params: { post: { title: "New post", body: "New post content" } }
    end
    assert_redirected_to user_path(@author)

    assert_no_difference("Comment.count") do
      post topic_post_comments_path(@topic, existing_post), params: { comment: { body: "New comment" } }
    end
    assert_redirected_to user_path(@author)
  end

  test "non-admins cannot ban users and a ban reason is required" do
    sign_in(@author)
    post ban_admin_user_path(@commenter.id), params: { reason: "" }
    assert_redirected_to root_path
    assert_not @commenter.reload.banned?

    sign_in(@admin)
    post ban_admin_user_path(@commenter.id), params: { reason: " " }
    assert_redirected_to admin_users_path
    assert_not @commenter.reload.banned?

    post ban_admin_user_path(@commenter.id), params: { reason: "x" * 501 }
    assert_redirected_to admin_users_path
    assert_not @commenter.reload.banned?
  end

  test "topics containing posts cannot be deleted" do
    Post.create!(topic: @topic, user: @author, title: "Keep this post", body: "Post content")
    sign_in(@admin)

    assert_no_difference("Topic.count") do
      delete admin_topic_path(@topic)
    end
    assert_redirected_to admin_topics_path
    assert Topic.exists?(@topic.id)
  end

  private

  def sign_in(user)
    post login_path, params: { email: user.email, password: "password123" }
  end
end
