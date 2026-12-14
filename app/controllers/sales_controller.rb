
class SalesController < ApplicationController
  before_action :authenticate_user!
  before_action :check_admin

  def kanri
  end

  private

  def check_admin
    redirect_to root_path, alert: "管理者権限が必要です。" unless current_user.admin?
  end
end
