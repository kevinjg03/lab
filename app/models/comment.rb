class Comment < ApplicationRecord
  belongs_to :post

  validates :body, presence: true
  validates :commenter_name, presence: true
end
