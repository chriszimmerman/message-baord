class CreateTopics < ActiveRecord::Migration[8.1]
  def change
    create_table :topics do |t|
      t.string :title, null: false
      t.text :description, null: false, default: ""

      t.timestamps
    end

    add_index :topics, "lower(title)", unique: true, name: "index_topics_on_lower_title"
  end
end
