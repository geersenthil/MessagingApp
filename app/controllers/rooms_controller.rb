class RoomsController < ApplicationController
  def index
    @rooms = Room.left_joins(:messages).group(:id)
                 .select('rooms.*, COUNT(messages.id) AS message_count')
                 .order(:name)
  end

  def new
    @room = Room.new
  end

  def create
    @room = Room.new(params.require(:room).permit(:name))
    if @room.save
      redirect_to @room, notice: "Room \"#{@room.name}\" created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @room = Room.find(params[:id])
    @rooms = Room.order(:name)
    @messages = @room.messages.includes(:user).order(:created_at).last(200)
  end
end
