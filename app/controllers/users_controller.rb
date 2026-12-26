class UsersController < ApplicationController
  skip_before_action :require_login, only: [:new, :create]
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  before_action :require_owner, only: [:edit, :update, :destroy]

  def index
    @users = User.where.not(id: current_user.id).order(:firstname, :lastname)
  end

  def show
  end

  def new
    @user = User.new
  end

  def edit
  end

  def create
    @user = User.new(user_params)
    if @user.save
      reset_session
      log_in @user
      redirect_to root_url, notice: "Welcome to Chatify, #{@user.firstname}!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    attrs = user_params
    attrs = attrs.except(:password, :password_confirmation) if attrs[:password].blank?
    if @user.update(attrs)
      redirect_to @user, notice: 'Profile updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    log_out
    redirect_to root_url, notice: 'Your account has been deleted.'
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def require_owner
    redirect_to users_url, alert: 'You can only edit your own account.' unless current_user == @user
  end

  def user_params
    params.require(:user).permit(:firstname, :lastname, :email, :password, :password_confirmation)
  end
end
