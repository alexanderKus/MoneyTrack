class Expense < ApplicationRecord
  enum :category, {
    food: 0,
    housing: 1,
    clothing: 2,
    hobby: 3,
    activities: 4,
    medicine: 5,
    street_food: 6,
    gifts: 7,
    subscriptions: 8
  }
  belongs_to :user
end
