class ExpensesController < ApplicationController
  before_action :set_expense, only: %i[ show edit update destroy ]

  # GET /expenses or /expenses.json
  def index
    @categories = ExpensesHelper::CATEGORIES
    @total = Current.user.expenses.all.sum(&:amount)
    @expenses = Current.user.expenses.get_expenses_sum_up_by_category()
    @expenses_amount = @expenses.values.map { |expenses| expenses.sum { |e| e.amount }.to_f }
  end

  # GET /expenses/monthly
  def monthly
    @expense = Expense.new
    @categories = ExpensesHelper::CATEGORIES
    @total = Current.user.expenses.all.sum(&:amount)
    @expenses = Current.user.expenses.where(created_at: Time.current.beginning_of_month..Time.current.end_of_month).order(created_at: :desc)
    @expense2 = Current.user.expenses.get_monthly_expenses_sum_up_by_category()
    @expenses_amount = @expense2.values.map { |expenses| expenses.sum { |e| e.amount }.to_f }
  end

  def trends
    # TODO: instead of 12, get min of 12 and difference of months between now and first expense
    @expenses = Current.user.expenses.get_trends(12)
    @months = @expenses.values.first.keys
    @datasets = @expenses.map do |category, data|
      {
        label: category,
        data: data.values
      }
    end
  end

  # GET /expenses/1 or /expenses/1.json
  def show
  end

  # GET /expenses/1/edit
  def edit
    @categories = ExpensesHelper::CATEGORIES
  end

  # POST /expenses or /expenses.json
  def create
    @expense = Expense.new(expense_params)
    @expense.user_id = Current.user.id

    respond_to do |format|
      if @expense.save
        format.html { redirect_to @expense, notice: "Expense was successfully created." }
        format.json { render :show, status: :created, location: @expense }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @expense.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /expenses/1 or /expenses/1.json
  def update
    respond_to do |format|
      if @expense.update(expense_params)
        format.html { redirect_to @expense, notice: "Expense was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @expense }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @expense.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /expenses/1 or /expenses/1.json
  def destroy
    @expense.destroy!

    respond_to do |format|
      format.html { redirect_to expenses_path, notice: "Expense was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_expense
      @expense = Current.user.expenses.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def expense_params
      params.expect(expense: [ :title, :amount, :category ])
    end

    def get_sum_of_expenses_of_given_category(name)
      @expenses.where(category: name).sum(&:amount)
    end
end
