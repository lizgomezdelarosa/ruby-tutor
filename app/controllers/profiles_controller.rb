class ProfilesController < ApplicationController
  before_action :authenticate_user!

  def show
    @user = current_user
    @assessments = @user.assessments.order(created_at: :desc)
    @last_assessment = @assessments.first
  end
end
