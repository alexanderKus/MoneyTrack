class Expense < ApplicationRecord
  enum :category, {
    food: 0,
    housing: 1
  }
  belongs_to :user
end
