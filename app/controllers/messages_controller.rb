class MessagesController < ApplicationController
  def create
    room = Room.find(params[:room_id])
    message = room.messages.build(user: current_user, chattext: params.dig(:message, :chattext))

    if message.save
      room.touch
      request.xhr? ? head(:created) : redirect_to(room)
    else
      request.xhr? ? head(:unprocessable_entity) : redirect_to(room, alert: "Message can't be blank.")
    end
  end
end
