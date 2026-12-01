class SeedGeneralTopic < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL
      INSERT INTO topics (title, description, created_at, updated_at)
      SELECT 'General', 'Open discussion for any topic.', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
      WHERE NOT EXISTS (
        SELECT 1 FROM topics WHERE lower(title) = 'general'
      )
    SQL
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "The General topic may contain user-created posts."
  end
end
