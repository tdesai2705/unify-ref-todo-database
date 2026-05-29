-- Create todos table
-- This table stores all todo items with relationships to users

CREATE TABLE IF NOT EXISTS todos (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    completed BOOLEAN DEFAULT FALSE,
    priority VARCHAR(20) DEFAULT 'medium',
    category VARCHAR(50),
    due_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key constraint
    CONSTRAINT fk_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,

    -- Check constraints
    CONSTRAINT todos_title_check CHECK (length(title) >= 1),
    CONSTRAINT todos_priority_check CHECK (priority IN ('high', 'medium', 'low'))
);

-- Create indexes for performance
CREATE INDEX idx_todos_user_id ON todos(user_id);
CREATE INDEX idx_todos_completed ON todos(completed);
CREATE INDEX idx_todos_priority ON todos(priority);
CREATE INDEX idx_todos_category ON todos(category);
CREATE INDEX idx_todos_due_date ON todos(due_date);
CREATE INDEX idx_todos_created_at ON todos(created_at);

-- Composite indexes for common queries
CREATE INDEX idx_todos_user_completed ON todos(user_id, completed);
CREATE INDEX idx_todos_user_priority ON todos(user_id, priority);

-- Create trigger to auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_todos_updated_at
    BEFORE UPDATE ON todos
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Add comments
COMMENT ON TABLE todos IS 'Todo items for each user';
COMMENT ON COLUMN todos.id IS 'Primary key - auto-incrementing todo ID';
COMMENT ON COLUMN todos.user_id IS 'Foreign key to users table';
COMMENT ON COLUMN todos.title IS 'Todo title/summary';
COMMENT ON COLUMN todos.description IS 'Detailed description (optional)';
COMMENT ON COLUMN todos.completed IS 'Completion status (true/false)';
COMMENT ON COLUMN todos.priority IS 'Priority level: high, medium, or low';
COMMENT ON COLUMN todos.category IS 'Custom category for organization';
COMMENT ON COLUMN todos.due_date IS 'Optional due date for task';
COMMENT ON COLUMN todos.created_at IS 'Todo creation timestamp';
COMMENT ON COLUMN todos.updated_at IS 'Last update timestamp (auto-updated)';
