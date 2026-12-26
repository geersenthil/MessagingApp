class PrivateMessagesController < ApplicationController
  before_action :set_recipient, only: [:show, :create]

  # GET /inbox
  def index
    @partners = current_user.conversation_partners
  end

  # GET /dm/:user_id
  def show
    @partners = current_user.conversation_partners
    @messages = PrivateMessage.between(current_user, @recipient).includes(:sender).order(:created_at).last(200)
  end

  # POST /dm/:user_id
  def create
    message = PrivateMessage.new(sender: current_user, user: @recipient,
                                 directmessage: params.dig(:private_message, :directmessage))
    if message.save
      request.xhr? ? head(:created) : redirect_to(conversation_path(@recipient))
    else
      request.xhr? ? head(:unprocessable_entity) : redirect_to(conversation_path(@recipient), alert: "Message can't be blank.")
    end
  end

  private

  def set_recipient
    @recipient = User.find(params[:user_id])
    redirect_to users_path, alert: "You can't message yourself." if @recipient == current_user
  end
end
