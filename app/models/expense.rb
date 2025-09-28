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
    subscriptions: 8,
    vacation: 9,
    beauty: 10
  }
  belongs_to :user

  def self.get_expenses_sum_up_by_category
    result = {}
    Expense.categories.each do |name, value|
      result[name] = Expense.where(category: name)
    end
    result
  end

  def self.get_monthly_expenses_sum_up_by_category(offset = 0)
    result = {}
    from = (Date.today << offset).beginning_of_month
    to = (Date.today << offset).end_of_month
    Expense.categories.each do |name, value|
      result[name] = Expense.where(created_at: from.beginning_of_month..to.end_of_month).where(category: name).order(created_at: :desc)
    end
    result
  end

  def self.get_trends(months_back = 12)
    # Generate last n months
    months = (0...months_back).map { |i| (Time.current - i.months).beginning_of_month }.reverse

    categories = Expense.distinct.pluck(:category)
    result = {}

    categories.each do |category|
      result[category] = months.each_with_object({}) do |month, hash|
        total = Expense.where(category: category)
                       .where(created_at: month..month.end_of_month)
                       .sum(:amount)
        hash[month.strftime("%b %Y")] = total
      end
    end

    result
  end
end
