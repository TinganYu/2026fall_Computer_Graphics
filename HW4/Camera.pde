public class Camera extends GameObject {
    Matrix4 projection = new Matrix4();
    Matrix4 worldView = new Matrix4();
    int wid;
    int hei;
    float near;
    float far;

    Camera() {
        wid = 256;
        hei = 256;
        worldView.makeIdentity();
        projection.makeIdentity();
        transform.position = new Vector3(0, 0, -50);
        name = "Camera";
    }

    Matrix4 inverseProjection() {
        Matrix4 invProjection = Matrix4.Zero();
        float a = projection.m[0];
        float b = projection.m[5];
        float c = projection.m[10];
        float d = projection.m[11];
        float e = projection.m[14];
        invProjection.m[0] = 1.0f / a;
        invProjection.m[5] = 1.0f / b;
        invProjection.m[11] = 1.0f / e;
        invProjection.m[14] = 1.0f / d;
        invProjection.m[15] = -c / (d * e);
        return invProjection;
    }

    Matrix4 Matrix() {
        return projection.mult(worldView);
    }

    void setSize(int w, int h, float n, float f) {
        wid = w;
        hei = h;
        near = n;
        far = f;
        // TODO HW3
        // This function takes four parameters, which are the width of the screen, the
        // height of the screen
        // the near plane and the far plane of the camera.
        // Where GH_FOV has been declared as a global variable.
        // Finally, pass the result into projection matrix.
        projection = Matrix4.Identity();
        float fovRadians = radians(GH_FOV) / 2.0f;
        float aspectRatio = (float) w / h;
        projection.m[5] = aspectRatio;
        projection.m[10] = (far / (far - near)) * tan(fovRadians);
        projection.m[11] = (far * near / (near - far)) * tan(fovRadians);
        projection.m[14] = tan(fovRadians);
        projection.m[15] = 0.0f;
    }

    void setPositionOrientation(Vector3 pos, float rotX, float rotY) {
        worldView = Matrix4.RotX(rotX).mult(Matrix4.RotY(rotY)).mult(Matrix4.Trans(pos.mult(-1)));
    }

    void setPositionOrientation() {
        worldView = Matrix4.RotX(transform.rotation.x).mult(Matrix4.RotY(transform.rotation.y))
                .mult(Matrix4.Trans(transform.position.mult(-1)));
    }

    void setPositionOrientation(Vector3 pos, Vector3 lookat) {
        // TODO HW3
        // This function takes two parameters, which are the position of the camera and
        // the point the camera is looking at.
        // We uses topVector = (0,1,0) to calculate the eye matrix.
        // Finally, pass the result into worldView matrix.
        Vector3 topVector = new Vector3(0, 1, 0);
        Vector3 viewVector = Vector3.sub(lookat, pos);
        viewVector.normalize();

        Vector3 rightVector = Vector3.cross(topVector, viewVector);
        rightVector.normalize();
        Vector3 upVector = Vector3.cross(viewVector, rightVector);
        upVector.normalize();

        Matrix4 rotation = Matrix4.Identity();
        rotation.m[0] = rightVector.x;
        rotation.m[1] = rightVector.y;
        rotation.m[2] = rightVector.z;
        rotation.m[4] = upVector.x;
        rotation.m[5] = upVector.y;
        rotation.m[6] = upVector.z;
        rotation.m[8] = viewVector.x;
        rotation.m[9] = viewVector.y;
        rotation.m[10] = viewVector.z;

        Matrix4 mirrorX = Matrix4.Identity();
        mirrorX.m[0] = -1.0f;
        worldView = mirrorX.mult(rotation).mult(Matrix4.Trans(pos.mult(-1)));
    }
}
