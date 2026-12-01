# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Set ADMIN_EMAIL and ADMIN_PASSWORD to create or update the initial administrator.
Topic.where("lower(title) = ?", "general").first_or_create!(
  title: "General",
  description: "Open discussion for any topic."
)

admin_email = ENV["ADMIN_EMAIL"].to_s.strip.downcase
admin_password = ENV["ADMIN_PASSWORD"].to_s

if admin_email.present? || admin_password.present?
  raise "Set both ADMIN_EMAIL and ADMIN_PASSWORD to provision an administrator" if admin_email.blank? || admin_password.blank?

  administrator = User.find_or_initialize_by(email: admin_email)
  administrator.assign_attributes(
    username: ENV.fetch("ADMIN_USERNAME", "admin"),
    password: admin_password,
    password_confirmation: admin_password,
    admin: true
  )
  administrator.save!
end
