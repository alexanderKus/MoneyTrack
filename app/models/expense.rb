class Expense < ApplicationRecord
  enum :category, {
    food: 0,
    housing: 1
  }
end
