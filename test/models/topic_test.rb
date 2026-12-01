require "test_helper"

class TopicTest < ActiveSupport::TestCase
  test "trims and validates topic titles" do
    topic = Topic.create!(title: "  General Discussion  ", description: "Talk about anything.")

    assert_equal "General Discussion", topic.title
  end

  test "requires a unique title and limits descriptions" do
    Topic.create!(title: "Announcements")
    duplicate = Topic.new(title: "announcements")
    long_description = Topic.new(title: "Another topic", description: "x" * 501)

    assert_not duplicate.valid?
    assert_not long_description.valid?
    assert_includes duplicate.errors.attribute_names, :title
    assert_includes long_description.errors.attribute_names, :description
  end
end
