class PlaylistPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    user == record.user
  end

  def create?
    user.present?
  end

  def new?
    create?
  end

  def update?
    user == record.user
  end

  def edit?
    update?
  end

  def destroy?
    user == record.user
  end

  def add_song?
    user == record.user
  end

  def remove_song?
    user == record.user
  end

  class Scope < Scope
    def resolve
      scope.where(user: user)
    end
  end
end
