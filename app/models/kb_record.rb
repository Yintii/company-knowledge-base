class KbRecord < ApplicationRecord
    enum :status, { draft: "draft", published: "published", pending: "pending" }
    has_one_attached :featured_image
    has_rich_text :description
    validates :name, presence: true
    belongs_to :user
    validates :user, presence: true
end
