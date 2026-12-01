class AddTitleToPosts < ActiveRecord::Migration[8.1]
  class MigrationPost < ActiveRecord::Base
    self.table_name = "posts"
  end

  def up
    add_column :posts, :title, :string
    MigrationPost.reset_column_information

    MigrationPost.find_each do |post|
      post.update_column(:title, post.body.truncate(200).presence || "Untitled")
    end

    change_column_null :posts, :title, false
  end

  def down
    remove_column :posts, :title
  end
end