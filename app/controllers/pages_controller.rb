class PagesController < ApplicationController
  def home
    if user_signed_in?
      @last_assessment = current_user.assessments.last
    end
  end
end
