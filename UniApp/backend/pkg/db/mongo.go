package db

import (
	"context"
	"fmt"
	"time"

	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

func NewMongo(ctx context.Context) (*mongo.Database, error) {
	uri := fmt.Sprintf("mongodb://%s:%s@%s:%s",
		getenv("MONGO_USER", "univercity"),
		getenv("MONGO_PASSWORD", "univercity"),
		getenv("MONGO_HOST", "localhost"),
		getenv("MONGO_PORT", "27017"),
	)

	ctx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()

	client, err := mongo.Connect(ctx, options.Client().ApplyURI(uri))
	if err != nil {
		return nil, fmt.Errorf("mongo connect: %w", err)
	}

	if err := client.Ping(ctx, nil); err != nil {
		return nil, fmt.Errorf("mongo ping: %w", err)
	}

	return client.Database(getenv("MONGO_DB", "univercity")), nil
}
