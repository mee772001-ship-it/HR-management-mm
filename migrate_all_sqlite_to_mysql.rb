require 'active_record'
require 'yaml'

# Load your Rails DB config with aliases enabled
db_config = YAML.load_file('config/database.yml', aliases: true)

# Define abstract SQLite base
class SqliteBase < ActiveRecord::Base
  self.abstract_class = true
end

SqliteBase.establish_connection(db_config['development'])

# Define abstract MySQL base
class MysqlBase < ActiveRecord::Base
  self.abstract_class = true
end

MysqlBase.establish_connection(db_config['mysql_migrate'])

# Get all table names from SQLite
tables = SqliteBase.connection.tables - [ 'schema_migrations', 'ar_internal_metadata' ]

puts "Tables to migrate: #{tables.join(', ')}"

tables.each do |table_name|
  puts "Migrating table: #{table_name}"

  sqlite_model = Class.new(SqliteBase) do
    self.table_name = table_name
  end

  mysql_model = Class.new(MysqlBase) do
    self.table_name = table_name
  end

  sqlite_model.find_each(batch_size: 1000) do |record|
    attrs = record.attributes.reject { |k, _| k == 'id' }

    begin
      mysql_model.create!(attrs)
    rescue => e
      puts "Failed to insert record in #{table_name}: #{e.message}"
    end
  end

  puts "Finished migrating #{table_name}"
end

puts "Migration completed!"
