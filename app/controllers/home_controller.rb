class HomeController < ApplicationController
  allow_unauthenticated_access
  before_action :resume_session, only: [ :index ]

  def index
    if Current.user
      redirect_to expenses_path
    end
  end
end
