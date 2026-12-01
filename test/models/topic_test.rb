require "test_helper"
require_relative "../../db/migrate/20261201140000_seed_general_topic"

class TopicTest < ActiveSupport::TestCase
  test "database migration seeds the General topic" do
    Topic.where("lower(title) = 'general'").delete_all
    SeedGeneralTopic.new.up
    topic = Topic.find_by!(title: "General")

    assert_equal "Open discussion for any topic.", topic.description
  end

  test "database migration preserves an existing General topic" do
    Topic.where("lower(title) = 'general'").delete_all
    existing_topic = Topic.create!(title: "General", description: "Custom description")
    SeedGeneralTopic.new.up

    assert_equal "Custom description", existing_topic.reload.description
    assert_equal 1, Topic.where("lower(title) = 'general'").count
  end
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
