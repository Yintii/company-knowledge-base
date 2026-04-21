class KbRecord < ApplicationRecord
    enum :status, { draft: "draft", published: "published" }
    has_one_attached :featured_image
    has_rich_text :description
    validates :name, presence: true
end
