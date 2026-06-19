class FavoritePolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def destroy?
    user == record.user
  end

  class Scope < Scope
    def resolve
      scope.where(user: user)
    end
  end
end
