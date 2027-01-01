require "mysql2"

DB = Mysql2::Client.new(
  host: "127.0.0.1",
  port: 3307,
  username: "root",
  password: "secret",
  database: "mini_twitter"
)

def query(sql, *params)
  DB.prepare(sql).execute(*params)
end

def create_user(username, display_name)
  query("INSERT INTO users (username, display_name) VALUES (?, ?)
         ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)",
        username, display_name)
  DB.last_id

end

def follow(follower_id, followee_id)
  query("INSERT IGNORE INTO follows (follower_id, followee_id) VALUES (?, ?)",
        follower_id, followee_id)
end

def post(user_id, body)
  query("INSERT INTO posts (user_id, body) VALUES (?, ?)", user_id, body)
end

def timeline(user_id)
  query("SELECT users.username, posts.body
         FROM posts
         JOIN follows ON follows.followee_id = posts.user_id
         JOIN users   ON users.id = posts.user_id
         WHERE follows.follower_id = ?
         ORDER BY posts.id DESC
         LIMIT 20", user_id).to_a
end


andrew = create_user("andrew", "drw_pndm")
amber = create_user("amber", "ambvnln")
rakim = create_user("rakim", "lebrw0ng_send")
kerby = create_user("kerby", "ker")

follow(andrew, amber)
follow(andrew, kerby)
follow(andrew, rakim)


if query("SELECT id FROM posts LIMIT 1").count == 0
  #post(andrew, "crush ko si amber <3")
  #post(rakim, "andrew parang bading amputa")
  #post(amber, "crush ko din is andrew")
  #post(kerby, "idol ko si SGA")
end



if ARGV.length == 2
  user = query("SELECT id FROM users WHERE username = ?", ARGV[0]).first

  if user
    post(user["id"], ARGV[1])
  else
    puts "No user named #{ARGV[0]}"
  end
end

puts "Data added!"

timeline(andrew).each do |row|
  puts "@#{row['username']}: #{row['body']}"
end