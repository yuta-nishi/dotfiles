---@class RexPathEntry
---@field parent table
---@field branch "before"|"after"

---Find the layout path from the root to a block.
---The path is appended as { parent = split_node, branch = "before"|"after" }.
---@param node table layout node
---@param block_id string
---@param path RexPathEntry[]
---@return RexPathEntry[]|nil path
local function find_path(node, block_id, path)
	if node.block_id == block_id then
		return path
	end
	if not node.split then
		return nil
	end

	path[#path + 1] = { parent = node, branch = "before" }
	local found = find_path(node.split.before, block_id, path)
	if found then
		return found
	end

	path[#path] = { parent = node, branch = "after" }
	found = find_path(node.split.after, block_id, path)
	if found then
		return found
	end

	path[#path] = nil
	return nil
end

---Return the block at the given edge of a layout subtree.
---@param node table layout node
---@param side "before"|"after"
---@return string|nil block_id
local function edge_block(node, side)
	if node.block_id then
		return node.block_id
	end
	if not node.split then
		return nil
	end

	local first, second = node.split.before, node.split.after
	if side == "after" then
		first, second = second, first
	end
	return edge_block(first, side) or edge_block(second, side)
end

---Return the active window and its tiled layer.
---@param view table session view
---@return table|nil window
---@return table|nil layer
local function active_tiled_layer(view)
	local window
	for _, candidate in ipairs(view.windows or {}) do
		if candidate.window_id == view.active_window_id then
			window = candidate
			break
		end
	end
	window = window or (view.windows or {})[1]
	if not window then
		return nil
	end
	for _, layer in ipairs(window.layers or {}) do
		if layer.kind == "tiled" then
			return window, layer
		end
	end
	return nil
end

rex.action({
	name = "smart_move",
	title = "Move Pane Smart",
	---Move the focused pane using the layout tree.
	---@param _ table action context
	---@param args table
	---@return boolean
	run = function(_, args)
		local direction = args and args.direction
		if direction ~= "left" and direction ~= "right" and direction ~= "up" and direction ~= "down" then
			return true
		end

		local view, err = rex.session.view({})
		if err or not view then
			return true
		end

		local window, layer = active_tiled_layer(view)
		if not window or not layer or not layer.layout then
			return true
		end

		local path = find_path(layer.layout, window.focused_block_id, {})
		if not path then
			pcall(rex.client.queue, "pane.move", { direction = direction })
			return true
		end
		if #path == 0 then
			return true
		end

		local orientation = (direction == "left" or direction == "right") and "horizontal" or "vertical"
		local side = (direction == "right" or direction == "down") and "after" or "before"
		local focus = window.focused_block_id

		---Move the focused block beside an anchor block.
		---@param anchor string|nil
		local function move_beside(anchor)
			if not anchor then
				return
			end
			rex.session.move_block({
				block_id = focus,
				anchor_block_id = anchor,
				direction = orientation,
				side = side,
				ratio = 0.5,
			})
		end

		-- i3/AeroSpace resolve moves from the container tree and sibling relations.
		-- before/after map to left/top and right/bottom.
		-- path holds the splits and branches from root to the focused block.
		-- Walk from the deepest split up and use the first sibling in the direction.
		local handled = false
		for i = #path, 1, -1 do
			local entry = path[i]
			local parent = entry.parent
			local sibling_branch = entry.branch == "before" and "after" or "before"
			local sibling_in_direction = (entry.branch == "before" and side == "after")
				or (entry.branch == "after" and side == "before")

			if parent.split.direction == orientation and sibling_in_direction then
				local sibling = parent.split[sibling_branch]
				-- Swap when the sibling is a window, like i3/AeroSpace MoveCommand.
				if i == #path and sibling.block_id then
					rex.session.swap_blocks({
						block_id = focus,
						other_block_id = sibling.block_id,
					})
				else
					-- A sibling container, or an ancestor match, is a deep move or move-out:
					-- place the block beside the edge window.
					move_beside(edge_block(sibling, side))
				end
				handled = true
				break
			end
		end

		if not handled then
			-- Perpendicular edges (for example, down on the rightmost of three columns)
			-- join beside the parent sibling's edge.
			local entry = path[#path]
			local sibling_branch = entry.branch == "before" and "after" or "before"
			move_beside(edge_block(entry.parent.split[sibling_branch], side))
		end

		return true
	end,
})

rex.bind("cmd+up", "session.previous")
rex.bind("cmd+down", "session.next")

rex.bind("cmd+g", "pane.split", { direction = "down" })
rex.bind("cmd+h", "pane.focus", { direction = "left" })
rex.bind("cmd+j", "pane.focus", { direction = "down" })
rex.bind("cmd+k", "pane.focus", { direction = "up" })
rex.bind("cmd+l", "pane.focus", { direction = "right" })
rex.bind("shift+cmd+h", "smart_move", { direction = "left" })
rex.bind("shift+cmd+j", "smart_move", { direction = "down" })
rex.bind("shift+cmd+k", "smart_move", { direction = "up" })
rex.bind("shift+cmd+l", "smart_move", { direction = "right" })
rex.unbind("alt+cmd+enter", "pane.float")
rex.bind("ctrl+cmd+enter", "pane.float")
