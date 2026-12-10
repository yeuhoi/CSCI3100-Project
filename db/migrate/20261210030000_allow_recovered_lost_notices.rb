class AllowRecoveredLostNotices < ActiveRecord::Migration[8.1]
  OLD_RULE = "(kind = 'lost' AND status = 'notice') OR (kind = 'found' AND status IN ('awaiting receipt','available','claim-pending','collected'))"
  NEW_RULE = OLD_RULE.sub("status = 'notice'", "status IN ('notice','recovered')")

  def up
    replace_status_constraint(NEW_RULE)
  end

  def down
    replace_status_constraint(OLD_RULE)
  end

  private

  def replace_status_constraint(expression)
    # PostgreSQL rewrites the expression in schema dumps, which can change its generated name.
    constraint = connection.check_constraints(:items).find do |check|
      check.expression.include?("'notice'") && check.expression.include?("'awaiting receipt'")
    end
    raise "Missing the item kind and status constraint" unless constraint

    remove_check_constraint :items, name: constraint.name
    add_check_constraint :items, expression, name: "items_kind_and_status"
  end
end
